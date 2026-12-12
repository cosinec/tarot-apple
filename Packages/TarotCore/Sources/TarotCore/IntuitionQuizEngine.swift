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
            return LocalizedText(zhCN: "新手", zhTW: "新手", en: "Beginner")
        case 80..<240:
            return LocalizedText(zhCN: "熟手", zhTW: "熟手", en: "Getting There")
        case 240..<520:
            return LocalizedText(zhCN: "高手", zhTW: "高手", en: "Skilled")
        default:
            return LocalizedText(zhCN: "牌义达人", zhTW: "牌義達人", en: "Expert")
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
            let kwCN = target.uprightKeywords.zhCN.joined(separator: "、")
            let kwTW = target.uprightKeywords.zhTW.joined(separator: "、")
            let kwEN = target.uprightKeywords.en.joined(separator: "、")
            prompt = LocalizedText(
                zhCN: "这组关键词说的是哪张牌？",
                zhTW: "這組關鍵詞說的是哪張牌？",
                en: "Which card do these keywords describe?"
            )
            clue = LocalizedText(zhCN: "「\(kwCN)」", zhTW: "「\(kwTW)」", en: "“\(kwEN)”")

        case .guidanceMatch:
            prompt = LocalizedText(
                zhCN: "这条建议来自哪张牌？",
                zhTW: "這條建議來自哪張牌？",
                en: "Which card gives this advice?"
            )
            clue = LocalizedText(
                zhCN: "“\(target.uprightMeaning.advice.zhCN)”",
                zhTW: "“\(target.uprightMeaning.advice.zhTW)”",
                en: "“\(target.uprightMeaning.advice.en)”"
            )

        case .elementalCorrespondence:
            prompt = LocalizedText(
                zhCN: "根据元素、星象和牌义，猜猜是哪张牌：",
                zhTW: "根據元素、星象和牌義，猜猜是哪張牌：",
                en: "Guess the card from its element, astrology and meaning:"
            )
            clue = LocalizedText(
                zhCN: "【\(target.element.localizedName.zhCN) · \(target.astrology.zhCN)】\(target.uprightMeaning.summary.zhCN)",
                zhTW: "【\(target.element.localizedName.zhTW) · \(target.astrology.zhTW)】\(target.uprightMeaning.summary.zhTW)",
                en: "[\(target.element.localizedName.en) · \(target.astrology.en)] \(target.uprightMeaning.summary.en)"
            )
        }

        let explanation = LocalizedText(
            zhCN: "「\(target.name.zhCN)」代表\(target.uprightKeywords.zhCN.joined(separator: "、"))。\(target.affirmation.zhCN)",
            zhTW: "「\(target.name.zhTW)」代表\(target.uprightKeywords.zhTW.joined(separator: "、"))。\(target.affirmation.zhTW)",
            en: "\(target.name.en) stands for \(target.uprightKeywords.en.joined(separator: ", ")). \(target.affirmation.en)"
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
