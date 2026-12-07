import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Personal Reading Journal timeline with reflection notes, mood tags, and trilingual spread recall.
public struct ReadingJournalView: View {
    @Bindable var store: TarotAppStore
    @State private var editingRecord: ReadingRecord?
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                if store.readings.isEmpty {
                    VStack(spacing: TarotSpacing.md) {
                        Image(systemName: "book.closed.circle.fill")
                            .font(.system(size: 52))
                            .foregroundStyle(Color(rgba: palette.accentGold).opacity(0.85))
                        Text(TarotStrings.emptyJournalTitle.resolve(store.locale))
                            .font(.system(.title3, design: .serif).weight(.bold))
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                        Text(TarotStrings.emptyJournalSubtitle.resolve(store.locale))
                            .font(.system(.subheadline, design: .rounded))
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 420)
                    }
                    .padding(TarotSpacing.xxl)
                    .frame(maxWidth: .infinity)
                    .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
                } else {
                    ForEach(store.readings) { record in
                        journalCard(record: record)
                    }
                }
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 110)
            .frame(maxWidth: 960)
            .frame(maxWidth: .infinity)
        }
        .sheet(item: $editingRecord) { record in
            TarotThemeContainer(preferences: store.preferences) {
                JournalNoteEditorSheet(store: store, record: record)
            }
        }
    }

    private func journalCard(record: ReadingRecord) -> some View {
        let spread = TarotSpreadsRegistry.spread(for: record.spreadId)

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            HStack {
                TarotGlassBadge(
                    text: spread.name.resolve(store.locale),
                    systemImage: spread.systemImage
                )
                TarotGlassBadge(
                    text: record.topic.localizedName.resolve(store.locale),
                    tint: palette.accentSecondary
                )
                if let mood = record.mood {
                    Text("\(mood.emoji) \(mood.localizedName.resolve(store.locale))")
                        .font(.caption)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                }
                Spacer()
                Text(record.createdAt, style: .date)
                    .font(.caption2)
                    .foregroundStyle(Color(rgba: palette.textMuted))
            }

            if !record.question.isEmpty {
                Text("“\(record.question)”")
                    .font(.system(.subheadline, design: .serif).italic())
                    .foregroundStyle(Color(rgba: palette.textPrimary))
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(record.drawnCards) { drawn in
                        if let card = TarotDeckCatalog.card(id: drawn.cardId) {
                            Button {
                                store.inspectedCard = card
                            } label: {
                                VStack(spacing: 4) {
                                    ProceduralTarotCardFaceView(
                                        card: card,
                                        orientation: drawn.orientation,
                                        locale: store.locale,
                                        compact: true
                                    )
                                    .frame(width: 56, height: 92)
                                    Text(card.name.resolve(store.locale))
                                        .font(.system(size: 10, weight: .medium, design: .serif))
                                        .foregroundStyle(Color(rgba: palette.textSecondary))
                                        .lineLimit(1)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }

            Text(record.synthesis.actionGuidance.resolve(store.locale))
                .font(.system(.caption, design: .rounded))
                .foregroundStyle(Color(rgba: palette.textSecondary))

            if !record.journalNote.isEmpty {
                Text(record.journalNote)
                    .font(.system(.caption, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .fill(Color.white.opacity(0.05))
                    )
            }

            HStack {
                Button {
                    editingRecord = record
                } label: {
                    Label(TarotStrings.journalNotePlaceholder.resolve(store.locale), systemImage: "pencil")
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .lineLimit(1)
                }
                .buttonStyle(.plain)

                Spacer()

                Button(role: .destructive) {
                    store.deleteReading(id: record.id)
                } label: {
                    Image(systemName: "trash")
                        .font(.caption)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }
}

private struct JournalNoteEditorSheet: View {
    @Bindable var store: TarotAppStore
    let record: ReadingRecord
    @State private var noteText: String
    @State private var mood: MoodTag?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.tarotPalette) private var palette

    init(store: TarotAppStore, record: ReadingRecord) {
        self.store = store
        self.record = record
        self._noteText = State(initialValue: record.journalNote)
        self._mood = State(initialValue: record.mood)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: TarotSpacing.lg) {
            HStack {
                Text(TarotStrings.tabJournal.resolve(store.locale))
                    .font(.system(.title3, design: .serif).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                }
                .buttonStyle(.plain)
            }

            HStack(spacing: 8) {
                ForEach(MoodTag.allCases) { item in
                    let active = mood == item
                    Button {
                        mood = item
                    } label: {
                        Text("\(item.emoji) \(item.localizedName.resolve(store.locale))")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(active ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 7)
                            .background(Capsule().fill(active ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08)))
                    }
                    .buttonStyle(.plain)
                }
            }

            TextEditor(text: $noteText)
                .scrollContentBackground(.hidden)
                .foregroundStyle(Color(rgba: palette.textPrimary))
                .padding(TarotSpacing.sm)
                .frame(minHeight: 140)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

            HStack {
                Spacer()
                Button {
                    store.updateJournalEntry(id: record.id, note: noteText, mood: mood)
                    dismiss()
                } label: {
                    Label(TarotStrings.saveToJournalButton.resolve(store.locale), systemImage: "checkmark")
                }
                .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
            }
            Spacer()
        }
        .padding(TarotSpacing.lg)
    }
}

/// Sanctuary preferences view supporting iOS modal sheets and native macOS `Settings` window embedding.
public struct TarotSettingsView: View {
    @Bindable var store: TarotAppStore
    public let isEmbeddedInMacSettings: Bool

    @Environment(\.dismiss) private var dismiss
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore, isEmbeddedInMacSettings: Bool = false) {
        self.store = store
        self.isEmbeddedInMacSettings = isEmbeddedInMacSettings
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.lg) {
                if !isEmbeddedInMacSettings {
                    HStack {
                        Text(TarotStrings.settingsTitle.resolve(store.locale))
                            .font(.system(.title2, design: .serif).weight(.bold))
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(Color(rgba: palette.textSecondary))
                        }
                        .buttonStyle(.plain)
                    }
                }

                // Trilingual Picker
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    Text(TarotStrings.languageLabel.resolve(store.locale))
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(Color(rgba: palette.accentGold))

                    HStack(spacing: 10) {
                        ForEach(TarotLocale.allCases) { option in
                            let selected = store.locale == option
                            Button {
                                store.setLocale(option)
                            } label: {
                                Text(option.displayName)
                                    .font(.system(.subheadline, design: .rounded).weight(.semibold))
                                    .foregroundStyle(selected ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 10)
                                    .background(
                                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                            .fill(selected ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08))
                                    )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                // Liquid Glass Celestial Palette Picker
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    Text(TarotStrings.themePresetLabel.resolve(store.locale))
                        .font(.system(.subheadline, design: .rounded).weight(.semibold))
                        .foregroundStyle(Color(rgba: palette.accentGold))

                    HStack(spacing: 10) {
                        ForEach(CelestialThemePreset.allCases) { preset in
                            let selected = store.preferences.themePreset == preset
                            let sample = CelestialPalette.palette(for: preset)
                            Button {
                                store.setThemePreset(preset)
                            } label: {
                                VStack(spacing: 8) {
                                    Circle()
                                        .fill(
                                            LinearGradient(
                                                colors: [
                                                    Color(rgba: sample.nebulaGlowPrimary),
                                                    Color(rgba: sample.accentGold),
                                                ],
                                                startPoint: .topLeading,
                                                endPoint: .bottomTrailing
                                            )
                                        )
                                        .frame(width: 28, height: 28)
                                    Text(preset.localizedName.resolve(store.locale))
                                        .font(.system(.caption, design: .rounded).weight(.semibold))
                                        .foregroundStyle(Color(rgba: palette.textPrimary))
                                }
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                        .fill(Color.white.opacity(selected ? 0.14 : 0.05))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                                .strokeBorder(
                                                    selected ? Color(rgba: palette.accentGold) : Color.clear,
                                                    lineWidth: 1.5
                                                )
                                        )
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                // Reading toggles
                VStack(spacing: TarotSpacing.md) {
                    Toggle(
                        TarotStrings.allowReversalsLabel.resolve(store.locale),
                        isOn: Binding(
                            get: { store.preferences.allowReversals },
                            set: { store.setAllowReversals($0) }
                        )
                    )
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .tint(Color(rgba: palette.accentGold))

                    Divider().overlay(Color.white.opacity(0.1))

                    Toggle(
                        TarotStrings.enableHapticsLabel.resolve(store.locale),
                        isOn: Binding(
                            get: { store.preferences.enableHaptics },
                            set: { store.setEnableHaptics($0) }
                        )
                    )
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .tint(Color(rgba: palette.accentGold))
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
            }
            .padding(TarotSpacing.lg)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
    }
}
