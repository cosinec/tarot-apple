import SwiftUI
import TarotCore
import TarotDesignSystem
import TarotDesignTokens
import TarotKit

/// Tarot Exploration hub organized into 3 clean, focused modes: Intuition Quiz, Classic Spreads (relocated from Home), and Birth Arcana.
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
            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                dailyOracleExplorationBanner

                TarotGlideSegmentedControl(
                    segments: PlaygroundSection.allCases.map { section in
                        TarotGlideSegmentedControl.Segment(
                            value: section,
                            label: section.title.resolve(store.locale),
                            accessibilityId: section.accessibilityId
                        )
                    },
                    selection: $store.playgroundSection
                )

                switch store.playgroundSection {
                case .intuitionQuiz:
                    intuitionQuizSection
                case .classicSpreads:
                    classicSpreadsSection
                case .birthTarot:
                    birthTarotCalculatorSection
                }
            }
            .padding(.horizontal, TarotSpacing.md)
            .padding(.top, TarotSpacing.xs)
            .padding(.bottom, 118)
            .frame(maxWidth: 1020)
            .frame(maxWidth: .infinity)
        }
        .tarotTabBarScrollTracking(store)
        .onAppear {
            if let saved = store.preferences.savedBirthDate {
                birthDate = saved
            }
        }
    }

    // MARK: - 0. Relocated Daily One-Card Oracle (今日星谕)

    private var dailyOracleExplorationBanner: some View {
        let todayRecord = store.todayDailyReading
        let todayCard: TarotCard? = todayRecord?.drawnCards.first.flatMap { TarotDeckCatalog.card(id: $0.cardId) }
        let todayOrientation = todayRecord?.drawnCards.first?.orientation ?? .upright
        let resolvedAnswer = todayRecord.map { SpreadSynthesisEngine.resolveQuestionAnswer(for: $0) }
        let moon = store.currentMoonPhase

        return HStack(spacing: TarotSpacing.md) {
            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    TarotStatusPill(
                        todayCard != nil
                            ? TarotStrings.dailyDrawnBadge.resolve(store.locale)
                            : TarotSpreadsRegistry.dailySpread.name.resolve(store.locale),
                        tone: todayCard != nil ? .positive : .accent,
                        showDot: true
                    )

                    TarotStatusPill(
                        "\(moon.name.resolve(store.locale)) · \(moon.illuminationPercent)%",
                        tone: .gold,
                        showDot: false
                    )
                }

                if let todayCard, let resolvedAnswer {
                    Text("\(todayCard.name.resolve(store.locale)) · \(todayOrientation.localizedName.resolve(store.locale))")
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Text(resolvedAnswer.directAnswer.resolve(store.locale))
                        .tarotFont(.body)
                        .foregroundStyle(Color(rgba: palette.textSecondary))
                        .lineLimit(2)
                } else {
                    Text(TarotSpreadsRegistry.dailySpread.tagline.resolve(store.locale))
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))

                    Button {
                        store.startDailyQuickDraw()
                    } label: {
                        Label(
                            TarotStrings.dailyDrawTitle.resolve(store.locale),
                            systemImage: "sun.max.fill"
                        )
                    }
                    .buttonStyle(LiquidGlassPrimaryButtonStyle(isProminent: false))
                    .accessibilityIdentifier("tarot.daily.quickdraw")
                }
            }

            Spacer(minLength: 8)

            Button {
                if let todayCard {
                    store.inspectedCard = todayCard
                } else {
                    store.startDailyQuickDraw()
                }
            } label: {
                Group {
                    if let todayCard {
                        ProceduralTarotCardFaceView(
                            card: todayCard,
                            orientation: todayOrientation,
                            locale: store.locale,
                            compact: true
                        )
                    } else {
                        TarotCardBackView(
                            compact: true,
                            isHighlighted: false,
                            edition: store.preferences.deckEdition
                        )
                    }
                }
                .frame(width: 68, height: 112)
                .shadow(color: Color(rgba: palette.accentGold).opacity(0.24), radius: 10, y: 4)
            }
            .buttonStyle(LiquidGlassInteractiveButtonStyle())
        }
        .padding(TarotSpacing.md)
        .tarotGlassSurface(.card, cornerRadius: TarotRadius.lg)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("tarot.explore.dailyOracle")
    }

    // MARK: - 1. Intuition Resonance Quiz

    private var intuitionQuizSection: some View {
        let quiz = store.currentQuiz
        let rank = IntuitionQuizEngine.academyRankTitle(for: store.quizProgress.insightXP)

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            HStack {
                Label(
                    TarotStrings.quizSectionTitle.resolve(store.locale),
                    systemImage: "graduationcap.fill"
                )
                .tarotFont(.cardTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))

                Spacer()

                TarotGlassBadge(
                    text: "\(rank.resolve(store.locale)) · \(store.quizProgress.insightXP) XP",
                    systemImage: "star.fill"
                )
            }

            VStack(alignment: .leading, spacing: TarotSpacing.md) {
                Text(quiz.prompt.resolve(store.locale))
                    .tarotFont(.body, weight: .medium)
                    .foregroundStyle(Color(rgba: palette.textSecondary))

                Text(quiz.clueSubtitle.resolve(store.locale))
                    .tarotFont(.sectionTitle)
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
                            .tarotFont(.body)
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
                        .tarotFont(.micro, weight: .semibold)
                        .foregroundStyle(Color(rgba: palette.accentGold))
                    Text(card.name.resolve(store.locale))
                        .tarotFont(.cardTitle)
                        .foregroundStyle(Color(rgba: palette.textPrimary))
                        .lineLimit(1)
                        .minimumScaleFactor(0.82)
                    Text(card.suit.localizedName.resolve(store.locale))
                        .tarotFont(.micro, weight: .regular)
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

    // MARK: - 2. Classic Tarot Spreads (Relocated from Home)

    private var classicSpreadsSection: some View {
        let ordered = store.homeOrderedSpreads
        let topRecommendedId = ordered.first?.id

        return VStack(alignment: .leading, spacing: TarotSpacing.md) {
            VStack(alignment: .leading, spacing: 4) {
                HStack {
                    Label(
                        TarotStrings.spreadsSectionTitle.resolve(store.locale),
                        systemImage: "sparkles.rectangle.stack.fill"
                    )
                    .tarotFont(.cardTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))

                    Spacer()

                    TarotGlassBadge(
                        text: store.homeSelectedTopic.localizedName.resolve(store.locale),
                        systemImage: store.homeSelectedTopic.systemImage
                    )
                }

                Text(TarotStrings.classicSpreadsSectionSubtitle.resolve(store.locale))
                    .tarotFont(.support)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
            }

            LazyVGrid(
                columns: [GridItem(.adaptive(minimum: 270), spacing: TarotSpacing.md)],
                spacing: TarotSpacing.md
            ) {
                ForEach(ordered) { spread in
                    SpreadGlassCard(
                        spread: spread,
                        isTopTopicMatch: spread.id == topRecommendedId,
                        locale: store.locale
                    ) {
                        store.startRitual(
                            spread: spread,
                            topic: store.homeSelectedTopic,
                            prefilledQuestion: store.homeQuestionText.trimmingCharacters(in: .whitespacesAndNewlines)
                        )
                    }
                }
            }
        }
    }

    // MARK: - 3. Birth, Soul & Yearly Major Arcana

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
                .tarotFont(.cardTitle)
                .foregroundStyle(Color(rgba: palette.textPrimary))

                Spacer()
            }

            HStack {
                Text(TarotStrings.birthDatePickerLabel.resolve(store.locale))
                    .tarotFont(.body, weight: .medium)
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
                    .tarotFont(.support, weight: .bold)
                    .foregroundStyle(Color(rgba: palette.accentGold))

                ProceduralTarotCardFaceView(
                    card: card,
                    orientation: .upright,
                    locale: store.locale,
                    compact: true
                )
                .frame(width: 106, height: 175)

                Text("\(card.roman) · \(card.name.resolve(store.locale))")
                    .tarotFont(.cardTitle)
                    .foregroundStyle(Color(rgba: palette.textPrimary))
                    .lineLimit(1)
                    .minimumScaleFactor(0.82)

                Text(card.uprightKeywords.resolve(store.locale).joined(separator: " · "))
                    .tarotFont(.micro, weight: .regular)
                    .foregroundStyle(Color(rgba: palette.textSecondary))
                    .lineLimit(1)
            }
            .padding(TarotSpacing.md)
            .frame(maxWidth: .infinity)
            .tarotGlassSurface(.card, cornerRadius: TarotRadius.md)
        }
        .buttonStyle(LiquidGlassInteractiveButtonStyle())
    }
}
