import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Personal Reading Journal timeline showcasing each question asked, its direct plain-language answer, drawn cards, and personal notes.
public struct ReadingJournalView: View {
    @Bindable var store: TarotAppStore
    @State private var editingRecord: ReadingRecord?
    @State private var detailRecord: ReadingRecord?
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                journalSummaryStrip

                if store.readings.isEmpty {
                    VStack(spacing: TarotSpacing.md) {
                        Image(systemName: "book.closed.circle.fill")
                            .font(.system(size: 48))
                            .foregroundStyle(Color(rgba: palette.accentGold).opacity(0.85))
                        Text(TarotStrings.emptyJournalTitle.resolve(store.locale))
                            .tarotFont(.sectionTitle)
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                        Text(TarotStrings.emptyJournalSubtitle.resolve(store.locale))
                            .tarotFont(.body)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .multilineTextAlignment(.center)
                            .frame(maxWidth: 420)
                    }
                    .padding(TarotSpacing.xxl)
                    .frame(maxWidth: .infinity)
                    .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
                    .accessibilityElement(children: .contain)
                    .accessibilityIdentifier("tarot.journal.empty")
                } else {
                    ForEach(store.readings) { record in
                        journalCard(record: record)
                    }
                }
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 118)
            .frame(maxWidth: 960)
            .frame(maxWidth: .infinity)
        }
        .tarotTabBarScrollTracking(store)
        .sheet(item: $editingRecord) { record in
            TarotThemeContainer(preferences: store.preferences, isSheetPresentation: true) {
                JournalNoteEditorSheet(store: store, record: record)
            }
        }
        .sheet(item: $detailRecord) { record in
            TarotThemeContainer(preferences: store.preferences, isSheetPresentation: true) {
                JournalRecordDetailView(record: record, locale: store.locale)
            }
        }
    }

    private var journalSummaryStrip: some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            HStack(spacing: TarotSpacing.sm) {
                HStack(spacing: 8) {
                    Image(systemName: "flame.fill")
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(store.collection.dailyStreak)")
                            .tarotFont(.cardTitle, design: .rounded, monospacedDigits: true)
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                        Text(TarotStrings.streakLabel.resolve(store.locale))
                            .tarotFont(.micro, weight: .medium)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)

                Divider()
                    .frame(height: 28)
                    .overlay(Color(rgba: palette.hairlineRing))

                HStack(spacing: 8) {
                    Image(systemName: "book.pages.fill")
                        .tarotFont(.control, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentSecondary))
                    VStack(alignment: .leading, spacing: 2) {
                        Text("\(store.readings.count)")
                            .tarotFont(.cardTitle, design: .rounded, monospacedDigits: true)
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                        Text(TarotStrings.savedReadingsCountLabel.resolve(store.locale))
                            .tarotFont(.micro, weight: .medium)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier("tarot.journal.summaryStrip")
    }

    private func journalCard(record: ReadingRecord) -> some View {
        let answer = SpreadSynthesisEngine.resolveQuestionAnswer(for: record)
        let verdictTone = journalVerdictTone(for: answer.tone)

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            // Tapping the summary opens the full reading. The card strip and buttons below remain separate controls.
            Button {
                detailRecord = record
            } label: {
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    HStack(spacing: 8) {
                        TarotGlassBadge(
                            text: record.topic.localizedName.resolve(store.locale),
                            systemImage: record.topic.systemImage
                        )
                        if let mood = record.mood {
                            Text("\(mood.emoji) \(mood.localizedName.resolve(store.locale))")
                                .tarotFont(.support, weight: .medium)
                                .foregroundStyle(Color(rgba: palette.textSecondary))
                        }
                        Spacer()
                        Text(record.createdAt, style: .date)
                            .tarotFont(.micro, weight: .regular, monospacedDigits: true)
                            .foregroundStyle(Color(rgba: palette.textMuted))
                    }

                    TarotStatusPill(
                        answer.conclusionBadge.resolve(store.locale),
                        tone: verdictTone,
                        showDot: true
                    )

                    Text("“\(answer.displayQuestion.resolve(store.locale))”")
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Text(answer.directAnswer.resolve(store.locale))
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 4) {
                        Spacer()
                        Text(TarotStrings.journalOpenDetailButton.resolve(store.locale))
                            .tarotFont(.support, weight: .semibold)
                        Image(systemName: "chevron.right")
                            .tarotFont(.micro, weight: .bold)
                    }
                    .foregroundStyle(Color(rgba: palette.accentGold))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityIdentifier("tarot.journal.record.\(record.id)")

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
                                    .frame(width: 60, height: 98)
                                    Text(card.name.resolve(store.locale))
                                        .tarotFont(.micro, weight: .semibold, design: .serif)
                                        .foregroundStyle(Color(rgba: palette.textPrimary))
                                        .lineLimit(1)
                                    Text(drawn.orientation.localizedName.resolve(store.locale))
                                        .tarotFont(.micro, weight: .medium)
                                        .foregroundStyle(
                                            drawn.orientation == .reversed
                                                ? Color(rgba: palette.accentSecondary)
                                                : Color(rgba: palette.accentGold)
                                        )
                                        .lineLimit(1)
                                }
                            }
                            .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        }
                    }
                }
            }

            if !record.journalNote.isEmpty {
                Text(record.journalNote)
                    .tarotFont(.body)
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
                        .tarotFont(.support, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                        .lineLimit(1)
                        .padding(.vertical, 4)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())

                Spacer()

                Button(role: .destructive) {
                    store.deleteReading(id: record.id)
                } label: {
                    Image(systemName: "trash")
                        .tarotFont(.support, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                        .frame(width: 32, height: 32)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
                .accessibilityIdentifier("tarot.journal.delete.\(record.id)")
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.journal.card.\(record.id)")
    }
}

private func journalVerdictTone(for tone: QuestionAnswerTone) -> TarotPillTone {
    switch tone {
    case .favorable: return .positive
    case .cautious: return .caution
    case .conditional, .balancedPaths: return .gold
    case .optionA, .optionB: return .accent
    }
}

/// Read-only full view of one saved reading: the answer, every card with its position and meaning,
/// next steps, and the user's note. Editing the note stays in the journal card (`JournalNoteEditorSheet`).
private struct JournalRecordDetailView: View {
    let record: ReadingRecord
    let locale: TarotLocale

    @Environment(\.dismiss) private var dismiss
    @Environment(\.tarotPalette) private var palette

    var body: some View {
        let answer = SpreadSynthesisEngine.resolveQuestionAnswer(for: record)
        let spread = TarotSpreadsRegistry.spread(for: record.spreadId)

        ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.lg) {
                HStack {
                    Text(TarotStrings.journalDetailTitle.resolve(locale))
                        .tarotFont(.sectionTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .tarotFont(.heroTitle)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .frame(width: 36, height: 36)
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityIdentifier("tarot.journal.detail.close")
                }

                // Question, verdict, and the full answer
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    HStack(spacing: 8) {
                        TarotGlassBadge(
                            text: record.topic.localizedName.resolve(locale),
                            systemImage: record.topic.systemImage
                        )
                        Spacer()
                        Text(record.createdAt, style: .date)
                            .tarotFont(.micro, weight: .regular, monospacedDigits: true)
                            .foregroundStyle(Color(rgba: palette.textMuted))
                    }

                    TarotStatusPill(
                        answer.conclusionBadge.resolve(locale),
                        tone: journalVerdictTone(for: answer.tone),
                        showDot: true
                    )

                    Text(answer.displayQuestion.resolve(locale))
                        .tarotFont(.sectionTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(answer.directAnswer.resolve(locale))
                        .tarotFont(.body, weight: .medium)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .fixedSize(horizontal: false, vertical: true)

                    Text(answer.plainBreakdown.resolve(locale))
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(TarotSpacing.md)
                .frame(maxWidth: .infinity, alignment: .leading)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                if let comparison = answer.twoPathComparison {
                    detailSection(TarotStrings.twoPathHeader.resolve(locale)) {
                        twoPathRow(title: comparison.pathATitle, score: comparison.pathAScore, summary: comparison.pathASummary)
                        twoPathRow(title: comparison.pathBTitle, score: comparison.pathBScore, summary: comparison.pathBSummary)
                        Text(comparison.recommendation.resolve(locale))
                            .tarotFont(.support, weight: .semibold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }

                if !answer.actionSteps.isEmpty {
                    detailSection(TarotStrings.practicalStepsHeader.resolve(locale)) {
                        ForEach(Array(answer.actionSteps.enumerated()), id: \.offset) { index, step in
                            HStack(alignment: .top, spacing: 10) {
                                Text("\(index + 1)")
                                    .tarotFont(.support, weight: .bold, monospacedDigits: true)
                                    .foregroundStyle(Color(rgba: palette.accentGold))
                                    .frame(width: 18, alignment: .leading)
                                Text(step.resolve(locale))
                                    .tarotFont(.body)
                                    .foregroundStyle(Color(rgba: palette.textSecondary))
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                }

                detailSection(TarotStrings.watchOutHeader.resolve(locale)) {
                    Text(answer.watchOut.resolve(locale))
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .fixedSize(horizontal: false, vertical: true)
                    Text(answer.timingHint.resolve(locale))
                        .tarotFont(.support)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                        .fixedSize(horizontal: false, vertical: true)
                }

                detailSection(TarotStrings.supportingCardsHeader.resolve(locale)) {
                    ForEach(record.drawnCards) { drawn in
                        cardRow(drawn: drawn, answer: answer, spread: spread)
                    }
                }

                if !record.journalNote.isEmpty {
                    detailSection(TarotStrings.journalDetailNoteHeader.resolve(locale)) {
                        Text(record.journalNote)
                            .tarotFont(.body)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
            }
            .padding(TarotSpacing.lg)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.journal.detail")
    }

    private func detailSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            Text(title)
                .tarotFont(.cardTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))
            content()
        }
        .padding(TarotSpacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }

    private func twoPathRow(title: LocalizedText, score: Int, summary: LocalizedText) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Text(title.resolve(locale))
                    .tarotFont(.support, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Spacer()
                Text("\(score)%")
                    .tarotFont(.support, weight: .bold, monospacedDigits: true)
                    .foregroundStyle(Color(rgba: palette.accentGold))
            }
            Text(summary.resolve(locale))
                .tarotFont(.support)
                .foregroundStyle(Color(rgba: palette.textSecondary))
                .fixedSize(horizontal: false, vertical: true)
        }
    }

    @ViewBuilder
    private func cardRow(drawn: DrawnCard, answer: QuestionReadingAnswer, spread: TarotSpread) -> some View {
        if let card = TarotDeckCatalog.card(id: drawn.cardId) {
            let insight = answer.slotInsights.first { $0.positionIndex == drawn.positionIndex }
            let positionTitle = insight?.plainRoleTitle.resolve(locale)
                ?? spread.positions.first { $0.index == drawn.positionIndex }?.title.resolve(locale)
                ?? ""
            let meaning = insight?.directMeaning.resolve(locale)
                ?? (drawn.orientation == .reversed ? card.reversedMeaning.summary : card.uprightMeaning.summary).resolve(locale)

            HStack(alignment: .top, spacing: 12) {
                ProceduralTarotCardFaceView(
                    card: card,
                    orientation: drawn.orientation,
                    locale: locale,
                    compact: true
                )
                .frame(width: 60, height: 98)

                VStack(alignment: .leading, spacing: 4) {
                    if !positionTitle.isEmpty {
                        Text(positionTitle)
                            .tarotFont(.micro, weight: .bold)
                            .foregroundStyle(Color(rgba: palette.accentGold))
                    }
                    Text(card.name.resolve(locale))
                        .tarotFont(.support, weight: .semibold, design: .serif)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                    Text(drawn.orientation.localizedName.resolve(locale))
                        .tarotFont(.micro, weight: .medium)
                        .foregroundStyle(
                            drawn.orientation == .reversed
                                ? Color(rgba: palette.accentSecondary)
                                : Color(rgba: palette.accentGold)
                        )
                    Text(meaning)
                        .tarotFont(.support)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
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
                    .tarotFont(.sectionTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .tarotFont(.heroTitle)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .frame(width: 36, height: 36)
                }
                .buttonStyle(LiquidGlassInteractiveButtonStyle())
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(MoodTag.allCases) { item in
                        let active = mood == item
                        Button {
                            mood = item
                        } label: {
                            Text("\(item.emoji) \(item.localizedName.resolve(store.locale))")
                                .tarotFont(.support, weight: .semibold)
                                .foregroundStyle(active ? Color(rgba: palette.canvasBottom) : Color(rgba: palette.textPrimary))
                                .padding(.horizontal, 12)
                                .padding(.vertical, 7)
                                .background(Capsule().fill(active ? Color(rgba: palette.accentGold) : Color.white.opacity(0.08)))
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    }
                }
            }

            TextEditor(text: $noteText)
                .scrollContentBackground(.hidden)
                .tarotFont(.body)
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
                            .tarotFont(.heroTitle)
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                        Spacer()
                        Button {
                            dismiss()
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .tarotFont(.heroTitle)
                                .foregroundStyle(Color(rgba: palette.textSecondary))
                                .frame(width: 38, height: 38)
                        }
                        .buttonStyle(LiquidGlassInteractiveButtonStyle())
                        .accessibilityIdentifier("tarot.settings.close")
                    }
                }

                // Account & Data Protection Card (Sign in with Apple / Phone OTP / Account Center)
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    TarotCardHeaderBar(
                        title: TarotStrings.accountSectionInSettingsTitle.resolve(store.locale),
                        systemImage: "person.crop.circle.badge.checkmark"
                    )

                    if let account = store.currentAccount {
                        HStack(spacing: TarotSpacing.sm) {
                            Image(systemName: account.provider.systemImage)
                                .tarotFont(.sectionTitle, weight: .semibold)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                                .frame(width: 40, height: 40)
                                .background(
                                    Circle()
                                        .fill(Color(rgba: palette.accentGold).opacity(0.14))
                                )

                            VStack(alignment: .leading, spacing: 3) {
                                Text(account.compactBadgeLabel)
                                    .tarotFont(.cardTitle)
                                    .foregroundStyle(Color(rgba: palette.textPrimary))
                                Text(account.maskedPhone ?? account.email ?? account.provider.localizedName.resolve(store.locale))
                                    .tarotFont(.support, monospacedDigits: true)
                                    .lineLimit(1)
                                    .minimumScaleFactor(0.85)
                                    .foregroundStyle(Color(rgba: palette.textSecondary))
                            }

                            Spacer()

                            Button {
                                dismiss()
                                store.handleTopAccountPillTap()
                            } label: {
                                Text(TarotStrings.accountCenterTitle.resolve(store.locale))
                                    .tarotFont(.support, weight: .semibold)
                                    .lineLimit(1)
                                    .fixedSize(horizontal: true, vertical: false)
                                    .foregroundStyle(Color(rgba: palette.accentGold))
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .tarotGlassSurface(.pill, cornerRadius: TarotRadius.pill)
                            }
                            .buttonStyle(LiquidGlassInteractiveButtonStyle())
                            .accessibilityIdentifier("tarot.settings.accountEntry")
                        }
                    } else {
                        Text(TarotStrings.guestModeCardSubtitle.resolve(store.locale))
                            .tarotFont(.body)
                            .foregroundStyle(Color(rgba: palette.textSecondary))

                        Button {
                            dismiss()
                            store.presentAuthOverlay()
                        } label: {
                            Label(
                                TarotStrings.authWelcomeTitle.resolve(store.locale),
                                systemImage: "person.badge.key.fill"
                            )
                            .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                        .accessibilityIdentifier("tarot.settings.accountEntry")
                    }
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                // Trilingual Picker (Beautiful UI gliding capsule segmented control)
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    TarotCardHeaderBar(
                        title: TarotStrings.languageLabel.resolve(store.locale),
                        systemImage: "globe"
                    )

                    TarotGlideSegmentedControl(
                        segments: TarotLocale.allCases.map { option in
                            TarotGlideSegmentedControl.Segment(
                                value: option,
                                label: option.displayName,
                                accessibilityId: "tarot.settings.locale.\(option.rawValue)"
                            )
                        },
                        selection: Binding(
                            get: { store.locale },
                            set: { store.setLocale($0) }
                        )
                    )
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                // Unified Typography & User Font Size Picker + Live Preview
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    TarotCardHeaderBar(
                        title: TarotStrings.fontSizeLabel.resolve(store.locale),
                        systemImage: "textformat.size"
                    ) {
                        TarotStatusPill(
                            store.preferences.fontScale.localizedName.resolve(store.locale),
                            tone: .gold,
                            showDot: false
                        )
                    }

                    TarotGlideSegmentedControl(
                        segments: TarotFontScale.allCases.map { option in
                            TarotGlideSegmentedControl.Segment(
                                value: option,
                                label: option.localizedName.resolve(store.locale),
                                accessibilityId: "tarot.settings.fontScale.\(option.rawValue)"
                            )
                        },
                        selection: Binding(
                            get: { store.preferences.fontScale },
                            set: { store.setFontScale($0) }
                        )
                    )

                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkles")
                                .tarotFont(.support, weight: .semibold)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                            Text(TarotStrings.fontSizePreviewTitle.resolve(store.locale))
                                .tarotFont(.cardTitle)
                                .foregroundStyle(Color(rgba: palette.textPrimary))
                        }

                        Text(TarotStrings.fontSizePreviewSample.resolve(store.locale))
                            .tarotFont(.body)
                            .foregroundStyle(Color(rgba: palette.textSecondary))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                    .padding(TarotSpacing.sm)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .fill(Color(rgba: palette.insetFieldFill))
                            .overlay(
                                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                    .strokeBorder(Color(rgba: palette.hairlineRing), lineWidth: 1)
                            )
                    )
                    .accessibilityElement(children: .combine)
                    .accessibilityIdentifier("tarot.settings.fontPreview")
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                // Tarot Deck & Card Style Gallery (4 Selectable Procedural Deck Editions)
                deckEditionGallerySection

                // Liquid Glass Celestial & Studio Slate Palette Picker
                VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                    TarotCardHeaderBar(
                        title: TarotStrings.themePresetLabel.resolve(store.locale),
                        systemImage: "paintpalette"
                    )

                    LazyVGrid(
                        columns: [
                            GridItem(.flexible(), spacing: 10),
                            GridItem(.flexible(), spacing: 10),
                        ],
                        spacing: 10
                    ) {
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
                                        .overlay(
                                            Circle().strokeBorder(Color(rgba: sample.hairlineRing), lineWidth: 1)
                                        )
                                    Text(preset.localizedName.resolve(store.locale))
                                        .tarotFont(.support, weight: .semibold)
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
                                                    selected ? Color(rgba: palette.accentGold) : Color(rgba: palette.hairlineRing),
                                                    lineWidth: selected ? 1.5 : 1.0
                                                )
                                        )
                                )
                            }
                            .buttonStyle(LiquidGlassInteractiveButtonStyle())
                            .accessibilityIdentifier("tarot.settings.theme.\(preset.rawValue)")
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
                    .tarotFont(.control, weight: .medium)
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
                    .tarotFont(.control, weight: .medium)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .tint(Color(rgba: palette.accentGold))
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

                // Legal & support links (plain external links)
                VStack(spacing: TarotSpacing.md) {
                    if let privacyURL = TarotLegalLinks.privacyPolicyURL {
                        Link(destination: privacyURL) {
                            settingsLinkLabel(TarotStrings.settingsPrivacyPolicyLink.resolve(store.locale))
                        }
                        .accessibilityIdentifier("tarot.settings.privacyLink")
                    }

                    Divider().overlay(Color.white.opacity(0.1))

                    if let supportURL = TarotLegalLinks.supportURL {
                        Link(destination: supportURL) {
                            settingsLinkLabel(TarotStrings.settingsSupportLink.resolve(store.locale))
                        }
                        .accessibilityIdentifier("tarot.settings.supportLink")
                    }
                }
                .padding(TarotSpacing.md)
                .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
            }
            .padding(TarotSpacing.lg)
            .frame(maxWidth: 620)
            .frame(maxWidth: .infinity)
        }
    }

    private func settingsLinkLabel(_ title: String) -> some View {
        HStack(spacing: 8) {
            Text(title)
                .tarotFont(.control, weight: .medium)
                .foregroundStyle(Color(rgba: palette.textPrimary))
            Spacer()
            Image(systemName: "arrow.up.right")
                .tarotFont(.support, weight: .semibold)
                .foregroundStyle(Color(rgba: palette.textMuted))
        }
        .contentShape(Rectangle())
    }

    private var deckEditionGallerySection: some View {
        let previewCard = TarotDeckCatalog.card(id: "major-17") ?? TarotDeckCatalog.allCards[0]

        return VStack(alignment: .leading, spacing: TarotSpacing.sm) {
            TarotCardHeaderBar(
                title: TarotStrings.deckEditionLabel.resolve(store.locale),
                systemImage: "rectangle.portrait.on.rectangle.portrait.angled.fill"
            ) {
                TarotStatusPill(
                    store.preferences.deckEdition.shortName.resolve(store.locale),
                    tone: .gold,
                    showDot: false
                )
            }

            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 10),
                    GridItem(.flexible(), spacing: 10),
                ],
                spacing: 10
            ) {
                ForEach(TarotDeckEdition.allCases) { edition in
                    let selected = store.preferences.deckEdition == edition
                    Button {
                        store.setDeckEdition(edition)
                    } label: {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack(spacing: 8) {
                                TarotCardBackView(
                                    compact: true,
                                    isHighlighted: selected,
                                    edition: edition
                                )
                                .frame(width: 64, height: 104)
                                .scaleEffect(0.62)
                                .frame(width: 40, height: 65)

                                ProceduralTarotCardFaceView(
                                    card: previewCard,
                                    orientation: .upright,
                                    locale: store.locale,
                                    compact: true,
                                    edition: edition
                                )
                                .frame(width: 64, height: 104)
                                .scaleEffect(0.62)
                                .frame(width: 40, height: 65)

                                Spacer(minLength: 0)

                                if selected {
                                    Image(systemName: "checkmark.circle.fill")
                                        .tarotFont(.control, weight: .bold)
                                        .foregroundStyle(Color(rgba: palette.accentGold))
                                }
                            }

                            Text(edition.traditionBadge.resolve(store.locale))
                                .tarotFont(.micro, weight: .bold)
                                .foregroundStyle(Color(rgba: palette.accentGold))
                                .lineLimit(1)

                            Text(edition.localizedName.resolve(store.locale))
                                .tarotFont(.support, weight: .bold)
                                .foregroundStyle(Color(rgba: palette.textPrimary))
                                .multilineTextAlignment(.leading)
                                .fixedSize(horizontal: false, vertical: true)

                            Text(edition.plainSummary.resolve(store.locale))
                                .tarotFont(.micro)
                                .foregroundStyle(Color(rgba: palette.textSecondary))
                                .multilineTextAlignment(.leading)
                                .lineLimit(3)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .padding(10)
                        .frame(maxWidth: .infinity, alignment: .topLeading)
                        .background(
                            RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                .fill(Color.white.opacity(selected ? 0.14 : 0.04))
                                .overlay(
                                    RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                                        .strokeBorder(
                                            selected ? Color(rgba: palette.accentGold) : Color(rgba: palette.hairlineRing),
                                            lineWidth: selected ? 1.5 : 1.0
                                        )
                                )
                        )
                    }
                    .buttonStyle(LiquidGlassInteractiveButtonStyle())
                    .accessibilityAddTraits(selected ? .isSelected : [])
                    .accessibilityIdentifier("tarot.settings.deck.\(edition.rawValue)")
                }
            }
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
    }
}
