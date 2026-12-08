import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// High-replayability Tarot Exploration Playground: Birth/Soul/Yearly Major Arcana Calculator + Intuition Resonance Quiz.
public struct AcademyPlaygroundView: View {
    @Bindable var store: TarotAppStore
    @State private var birthDate: Date = {
        var comps = DateComponents()
        comps.year = 1998
        comps.month = 8
        comps.day = 18
        return Calendar(identifier: .gregorian).date(from: comps) ?? Date()
    }()
    @Environment(\.tarotPalette) private var palette

    public init(store: TarotAppStore) {
        self.store = store
    }

    public var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: TarotSpacing.xl) {
                birthTarotCalculatorSection
                intuitionQuizSection
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 118)
            .frame(maxWidth: 1020)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            if let saved = store.preferences.savedBirthDate {
                birthDate = saved
            }
        }
    }

    // MARK: - Birth, Soul & Yearly Major Arcana

    private var birthTarotCalculatorSection: some View {
        let reading = TarotAstrologyEngine.calculateBirthTarot(birthDate: birthDate)
        let personalityCard = TarotDeckCatalog.majorCard(number: reading.personalityMajorNumber)
        let soulCard = TarotDeckCatalog.majorCard(number: reading.soulMajorNumber)
        let yearlyCard = TarotDeckCatalog.majorCard(number: reading.yearlyMajorNumber)

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            HStack {
                Label(
                    TarotStrings.birthTarotSectionTitle.resolve(store.locale),
                    systemImage: "sparkles"
                )
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(Color(rgba: palette.textPrimary))

                Spacer()
            }

            HStack {
                Text(TarotStrings.birthDatePickerLabel.resolve(store.locale))
                    .font(.system(.subheadline, design: .rounded))
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                Spacer()
                DatePicker(
                    "",
                    selection: Binding(
                        get: { birthDate },
                        set: { newDate in
                            birthDate = newDate
                            store.setSavedBirthDate(newDate)
                        }
                    ),
                    displayedComponents: .date
                )
                .labelsHidden()
            }
            .padding(TarotSpacing.md)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 180), spacing: TarotSpacing.md)],
                spacing: TarotSpacing.md
            ) {
                if let personalityCard {
                    birthArcanaTile(
                        roleTitle: TarotStrings.personalityCardTitle.resolve(store.locale),
                        card: personalityCard
                    )
                }
                if let soulCard {
                    birthArcanaTile(
                        roleTitle: TarotStrings.soulCardTitle.resolve(store.locale),
                        card: soulCard
                    )
                }
                if let yearlyCard {
                    birthArcanaTile(
                        roleTitle: "\(reading.referenceYear) · \(TarotStrings.yearlyCardTitle.resolve(store.locale))",
                        card: yearlyCard
                    )
                }
            }
        }
    }

    private func birthArcanaTile(roleTitle: String, card: TarotCard) -> some View {
        Button {
            store.inspectedCard = card
        } label: {
            VStack(spacing: 10) {
                Text(roleTitle)
                    .font(.system(.caption, design: .rounded).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.accentGold))

                ProceduralTarotCardFaceView(
                    card: card,
                    orientation: .upright,
                    locale: store.locale,
                    compact: true
                )
                .frame(width: 106, height: 175)

                Text("\(card.roman) · \(card.name.resolve(store.locale))")
                    .font(.system(.subheadline, design: .serif).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .lineLimit(1)

                Text(card.uprightKeywords.resolve(store.locale).joined(separator: " · "))
                    .font(.caption2)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .lineLimit(1)
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
    }

    // MARK: - Intuition Resonance Quiz

    private var intuitionQuizSection: some View {
        let quiz = store.currentQuiz
        let rank = IntuitionQuizEngine.academyRankTitle(for: store.quizProgress.insightXP)

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            HStack {
                Label(
                    TarotStrings.quizSectionTitle.resolve(store.locale),
                    systemImage: "graduationcap.fill"
                )
                .font(.system(.headline, design: .serif).weight(.bold))
                .foregroundStyle(Color(rgba: palette.textPrimary))

                Spacer()

                TarotGlassBadge(
                    text: "\(rank.resolve(store.locale)) · \(store.quizProgress.insightXP) XP",
                    systemImage: "star.fill"
                )
            }

            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                Text(quiz.prompt.resolve(store.locale))
                    .font(.system(.subheadline, design: .rounded).weight(.medium))
                    .foregroundStyle(Color(rgba: palette.textSecondary))

                Text(quiz.clueSubtitle.resolve(store.locale))
                    .font(.system(.title3, design: .serif).weight(.bold))
                    .foregroundStyle(Color(rgba: palette.accentGold))
                    .fixedSize(horizontal: false, vertical: true)

                LazyVGrid(
                    columns: [GridItem(.adaptive(minimum: 200), spacing: TarotSpacing.sm)],
                    spacing: TarotSpacing.sm
                ) {
                    ForEach(Array(quiz.optionCardIds.enumerated()), id: \.offset) { idx, cardId in
                        if let optionCard = TarotDeckCatalog.card(id: cardId) {
                            quizOptionButton(index: idx, card: optionCard, quiz: quiz)
                        }
                    }
                }

                if store.selectedQuizOptionIndex != nil {
                    VStack(alignment: .leading, spacing: TarotSpacing.sm) {
                        Text(quiz.explanation.resolve(store.locale))
                            .font(.system(.caption, design: .rounded))
                            .foregroundStyle(Color(rgba: palette.textPrimary))
                            .accessibilityIdentifier("tarot.quiz.explanation")

                        HStack {
                            Spacer()
                            Button {
                                store.nextQuizQuestion()
                            } label: {
                                Label(TarotStrings.nextQuestionButton.resolve(store.locale), systemImage: "arrow.right")
                            }
                            .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: true))
                            .accessibilityIdentifier("tarot.quiz.next")
                        }
                    }
                    .padding(.top, 4)
                }
            }
            .padding(TarotSpacing.lg)
            .tarotGlassSurface(.hero, cornerRadius: TarotRadius.lg)
        }
    }

    private func quizOptionButton(index: Int, card: TarotCard, quiz: TarotQuizQuestion) -> some View {
        let answered = store.selectedQuizOptionIndex != nil
        let isCorrect = index == quiz.correctOptionIndex
        let isPicked = store.selectedQuizOptionIndex == index

        let borderColor: Color = {
            guard answered else { return Color.white.opacity(0.14) }
            if isCorrect { return Color.green.opacity(0.85) }
            if isPicked { return Color.orange.opacity(0.85) }
            return Color.white.opacity(0.08)
        }()

        return Button {
            store.answerQuiz(optionIndex: index)
        } label: {
            HStack(spacing: 10) {
                ProceduralTarotCardFaceView(
                    card: card,
                    orientation: .upright,
                    locale: store.locale,
                    compact: true
                )
                .frame(width: 42, height: 68)

                VStack(alignment: .leading, spacing: 3) {
                    Text(card.roman)
                        .font(.caption2)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(card.name.resolve(store.locale))
                        .font(.system(.subheadline, design: .serif).weight(.bold))
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .lineLimit(1)
                    Text(card.suit.localizedName.resolve(store.locale))
                        .font(.caption2)
                        .foregroundStyle(Color(rgba: palette.textMuted))
                }
                Spacer()
                if answered && isCorrect {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundStyle(.green)
                }
            }
            .padding(10)
            .background(
                RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                    .fill(Color.white.opacity(0.05))
                    .overlay(
                        RoundedRectangle(cornerRadius: TarotRadius.sm, style: .continuous)
                            .strokeBorder(borderColor, lineWidth: answered && (isCorrect || isPicked) ? 1.6 : 1.0)
                    )
            )
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
        .disabled(answered)
        .accessibilityIdentifier("tarot.quiz.option.\(index)")
    }
}
