import Foundation
import TarotKit

public enum QuizQuestionKind: String, Codable, Sendable, CaseIterable {
    case archetypeKeywords
    case guidanceMatch
    case elementalCorrespondence
}

public struct TarotQuizQuestion: Codable, Sendable, Equatable, Identifiable {
    public let id: String
    public let kind: QuizQuestionKind
    public let targetCardId: String
    public let prompt: LocalizedText
    public let clueSubtitle: LocalizedText
    public let optionCardIds: [String]
    public let correctOptionIndex: Int
    public let explanation: LocalizedText

    public init(
        id: String = UUID().uuidString,
        kind: QuizQuestionKind,
        targetCardId: String,
        prompt: LocalizedText,
        clueSubtitle: LocalizedText,
        optionCardIds: [String],
        correctOptionIndex: Int,
        explanation: LocalizedText
    ) {
        self.id = id
        self.kind = kind
        self.targetCardId = targetCardId
        self.prompt = prompt
        self.clueSubtitle = clueSubtitle
        self.optionCardIds = optionCardIds
        self.correctOptionIndex = correctOptionIndex
        self.explanation = explanation
    }
}

public enum IntuitionQuizEngine {
    public static func academyRankTitle(for insightXP: Int) -> LocalizedText {
        switch insightXP {
        case ..<80:
            return LocalizedText(zhCN: "星尘学徒", zhTW: "星塵學徒", en: "Stardust Apprentice")
        case 80..<240:
            return LocalizedText(zhCN: "银月占卜师", zhTW: "銀月占卜師", en: "Silver Moon Reader")
        case 240..<520:
            return LocalizedText(zhCN: "星穹秘仪师", zhTW: "星穹秘儀師", en: "Celestial Adept")
        default:
            return LocalizedText(zhCN: "以太高阶导师", zhTW: "以太高階導師", en: "Aether Grand Mystic")
        }
    }

    public static func generateQuestion<R: TarotRandomSource>(
        deck: [TarotCard] = TarotDeckCatalog.allCards,
        using rng: inout R
    ) -> TarotQuizQuestion {
        let pool = deck.count >= 4 ? deck : TarotDeckCatalog.allCards
        let shuffled = TarotShuffleEngine.shuffle(pool, using: &rng)
        let candidates = Array(shuffled.prefix(4))
        let correctIndex = Int(rng.nextUInt64() % UInt64(candidates.count))
        let target = candidates[correctIndex]

        let kinds = QuizQuestionKind.allCases
        let kind = kinds[Int(rng.nextUInt64() % UInt64(kinds.count))]

        let prompt: LocalizedText
        let clue: LocalizedText

        switch kind {
        case .archetypeKeywords:
            let kwCN = target.uprightKeywords.zhCN.joined(separator: " · ")
            let kwTW = target.uprightKeywords.zhTW.joined(separator: " · ")
            let kwEN = target.uprightKeywords.en.joined(separator: " · ")
            prompt = LocalizedText(
                zhCN: "凭直觉与牌义感应：以下哪张塔罗牌最契合这组正位核心频率？",
                zhTW: "憑直覺與牌義感應：以下哪張塔羅牌最契合這組正位核心頻率？",
                en: "Which Tarot card resonates with these upright archetype keywords?"
            )
            clue = LocalizedText(zhCN: "「\(kwCN)」", zhTW: "「\(kwTW)」", en: "“\(kwEN)”")

        case .guidanceMatch:
            prompt = LocalizedText(
                zhCN: "当牌面传递出以下行动箴言时，它对应的是哪一张牌？",
                zhTW: "當牌面傳遞出以下行動箴言時，它對應的是哪一張牌？",
                en: "Which card delivers this guiding counsel and affirmation?"
            )
            clue = LocalizedText(
                zhCN: "“\(target.uprightMeaning.advice.zhCN)”",
                zhTW: "“\(target.uprightMeaning.advice.zhTW)”",
                en: "“\(target.uprightMeaning.advice.en)”"
            )

        case .elementalCorrespondence:
            prompt = LocalizedText(
                zhCN: "结合元素星象与牌义摘要，辨识出正在呼唤你的那张牌：",
                zhTW: "結合元素星象與牌義摘要，辨識出正在呼喚你的那張牌：",
                en: "Identify the card from its astrological element and core essence:"
            )
            clue = LocalizedText(
                zhCN: "【\(target.element.localizedName.zhCN) · \(target.astrology.zhCN)】\(target.uprightMeaning.summary.zhCN)",
                zhTW: "【\(target.element.localizedName.zhTW) · \(target.astrology.zhTW)】\(target.uprightMeaning.summary.zhTW)",
                en: "[\(target.element.localizedName.en) · \(target.astrology.en)] \(target.uprightMeaning.summary.en)"
            )
        }

        let explanation = LocalizedText(
            zhCN: "「\(target.name.zhCN)」象征\(target.uprightKeywords.zhCN.joined(separator: "、"))。心念肯定语：\(target.affirmation.zhCN)",
            zhTW: "「\(target.name.zhTW)」象徵\(target.uprightKeywords.zhTW.joined(separator: "、"))。心念肯定語：\(target.affirmation.zhTW)",
            en: "\(target.name.en) embodies \(target.uprightKeywords.en.joined(separator: ", ")). Affirmation: \(target.affirmation.en)"
        )

        return TarotQuizQuestion(
            kind: kind,
            targetCardId: target.id,
            prompt: prompt,
            clueSubtitle: clue,
            optionCardIds: candidates.map(\.id),
            correctOptionIndex: correctIndex,
            explanation: explanation
        )
    }

    public static func recordAnswer(
        isCorrect: Bool,
        into progress: inout QuizProgressSnapshot
    ) {
        progress.totalAnswered += 1
        if isCorrect {
            progress.totalCorrect += 1
            progress.currentStreak += 1
            progress.bestStreak = max(progress.bestStreak, progress.currentStreak)
            let streakBonus = min(20, (progress.currentStreak - 1) * 4)
            progress.insightXP += 15 + streakBonus
        } else {
            progress.currentStreak = 0
            progress.insightXP += 3
        }
    }
}
