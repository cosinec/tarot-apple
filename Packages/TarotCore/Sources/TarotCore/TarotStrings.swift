import Foundation
import TarotKit

/// Centralized trilingual UI copy catalog (`zh-CN`, `zh-TW`, `en`).
public enum TarotStrings {
    // MARK: - Brand & Navigation Tabs
    public static let appTitle = LocalizedText(
        zhCN: "星璃塔罗",
        zhTW: "星璃塔羅",
        en: "Aether Tarot"
    )
    public static let appSubtitle = LocalizedText(
        zhCN: "液态星光 · 直觉与原型的静谧圣殿",
        zhTW: "液態星光 · 直覺與原型的靜謐聖殿",
        en: "Liquid Starlight · Sanctuary of Archetypes & Intuition"
    )

    public static let tabSanctuary = LocalizedText(
        zhCN: "星殿占卜",
        zhTW: "星殿占卜",
        en: "Sanctuary"
    )
    public static let tabCompendium = LocalizedText(
        zhCN: "全牌图鉴",
        zhTW: "全牌圖鑑",
        en: "Arcana"
    )
    public static let tabPlayground = LocalizedText(
        zhCN: "秘仪工坊",
        zhTW: "秘儀工坊",
        en: "Academy"
    )
    public static let tabJournal = LocalizedText(
        zhCN: "命运手札",
        zhTW: "命運手札",
        en: "Journal"
    )

    // MARK: - Sanctuary Home
    public static let dailyDrawTitle = LocalizedText(
        zhCN: "开启今日星谕",
        zhTW: "開啟今日星諭",
        en: "Draw Daily Oracle"
    )
    public static let dailyDrawnBadge = LocalizedText(
        zhCN: "今日星谕已点亮",
        zhTW: "今日星諭已點亮",
        en: "Today's Oracle Illuminated"
    )
    public static let spreadsSectionTitle = LocalizedText(
        zhCN: "选择星阵秘仪",
        zhTW: "選擇星陣秘儀",
        en: "Choose Your Spread"
    )
    public static let streakLabel = LocalizedText(
        zhCN: "连续静心占卜",
        zhTW: "連續靜心占卜",
        en: "Mindful Streak"
    )
    public static let collectionProgressLabel = LocalizedText(
        zhCN: "图鉴已点亮",
        zhTW: "圖鑑已點亮",
        en: "Arcana Illuminated"
    )

    // MARK: - 4-Stage Interactive Ritual
    public static let stageIntention = LocalizedText(
        zhCN: "凝神定念",
        zhTW: "凝神定念",
        en: "Intention"
    )
    public static let stageShuffle = LocalizedText(
        zhCN: "洗牌切牌",
        zhTW: "洗牌切牌",
        en: "Shuffle & Cut"
    )
    public static let stageFanDraw = LocalizedText(
        zhCN: "星扇抽牌",
        zhTW: "星扇抽牌",
        en: "Arcana Draw"
    )
    public static let stageReveal = LocalizedText(
        zhCN: "翻牌解读",
        zhTW: "翻牌解讀",
        en: "Revelation"
    )

    public static let questionPlaceholder = LocalizedText(
        zhCN: "在心中默念你的困惑，或写下想探索的问题（可留空获取开放指引）…",
        zhTW: "在心中默念你的困惑，或寫下想探索的問題（可留空獲取開放指引）…",
        en: "Hold your question gently in mind or write it here (optional for open guidance)…"
    )
    public static let inspirationPromptsLabel = LocalizedText(
        zhCN: "灵感提问参考",
        zhTW: "靈感提問參考",
        en: "Suggested Questions"
    )
    public static let beginShuffleButton = LocalizedText(
        zhCN: "进入星轨洗牌",
        zhTW: "進入星軌洗牌",
        en: "Enter Celestial Shuffle"
    )
    public static let shuffleTapButton = LocalizedText(
        zhCN: "注入直觉洗牌",
        zhTW: "注入直覺洗牌",
        en: "Infuse Shuffle"
    )
    public static let cutRatioLabel = LocalizedText(
        zhCN: "滑动选择切牌分割点",
        zhTW: "滑動選擇切牌分割點",
        en: "Slide to Cut the Deck"
    )
    public static let proceedToDrawButton = LocalizedText(
        zhCN: "展开 78 张星扇牌阵",
        zhTW: "展開 78 張星扇牌陣",
        en: "Unfold 78-Card Star Fan"
    )
    public static let quickIntuitionDrawButton = LocalizedText(
        zhCN: "凭第一直觉一键补齐",
        zhTW: "憑第一直覺一鍵補齊",
        en: "Quick Intuitive Draw"
    )
    public static let revealAllButton = LocalizedText(
        zhCN: "一键翻开全部星牌",
        zhTW: "一鍵翻開全部星牌",
        en: "Reveal All Cards"
    )
    public static let tapCardToFlipHint = LocalizedText(
        zhCN: "轻触未翻开的牌面，倾听每一席位的启示",
        zhTW: "輕觸未翻開的牌面，傾聽每一席位的啟示",
        en: "Tap each face-down card to unveil its position wisdom"
    )
    public static let synthesisSectionTitle = LocalizedText(
        zhCN: "元素尊贵度 · 全阵能量合参",
        zhTW: "元素尊貴度 · 全陣能量合參",
        en: "Elemental Dignity · Holistic Synthesis"
    )
    public static let actionAdviceTitle = LocalizedText(
        zhCN: "核心行动指引",
        zhTW: "核心行動指引",
        en: "Actionable Counsel"
    )
    public static let saveToJournalButton = LocalizedText(
        zhCN: "收入命运手札",
        zhTW: "收入命運手札",
        en: "Save to Journal"
    )
    public static let savedBadge = LocalizedText(
        zhCN: "已存入命运手札",
        zhTW: "已存入命運手札",
        en: "Saved in Journal"
    )

    // MARK: - Compendium
    public static let searchCardsPlaceholder = LocalizedText(
        zhCN: "搜索牌名、罗马数字或关键词…",
        zhTW: "搜尋牌名、羅馬數字或關鍵詞…",
        en: "Search card name, numeral, or keyword…"
    )
    public static let allSuitsFilter = LocalizedText(
        zhCN: "全部 78 张",
        zhTW: "全部 78 張",
        en: "All 78"
    )
    public static let affirmationTitle = LocalizedText(
        zhCN: "心念肯定语",
        zhTW: "心念肯定語",
        en: "Soul Affirmation"
    )

    // MARK: - Academy / Playground
    public static let birthTarotSectionTitle = LocalizedText(
        zhCN: "本命灵魂牌 · 流年大阿卡纳",
        zhTW: "本命靈魂牌 · 流年大阿爾克那",
        en: "Birth & Yearly Major Arcana"
    )
    public static let birthDatePickerLabel = LocalizedText(
        zhCN: "选择出生年月日",
        zhTW: "選擇出生年月日",
        en: "Select Birth Date"
    )
    public static let personalityCardTitle = LocalizedText(
        zhCN: "外在人格牌",
        zhTW: "外在人格牌",
        en: "Personality Arcana"
    )
    public static let soulCardTitle = LocalizedText(
        zhCN: "核心灵魂牌",
        zhTW: "核心靈魂牌",
        en: "Soul Arcana"
    )
    public static let yearlyCardTitle = LocalizedText(
        zhCN: "年度成长牌",
        zhTW: "年度成長牌",
        en: "Current Year Arcana"
    )
    public static let quizSectionTitle = LocalizedText(
        zhCN: "直觉共鸣试炼场",
        zhTW: "直覺共鳴試煉場",
        en: "Intuition Resonance Quiz"
    )
    public static let nextQuestionButton = LocalizedText(
        zhCN: "下一道星谕试炼",
        zhTW: "下一道星諭試煉",
        en: "Next Trial"
    )

    // MARK: - Journal & Settings
    public static let emptyJournalTitle = LocalizedText(
        zhCN: "尚无星殿占卜记录",
        zhTW: "尚無星殿占卜記錄",
        en: "Your Reading Journal Awaits"
    )
    public static let emptyJournalSubtitle = LocalizedText(
        zhCN: "每一次静心抽牌与感悟，都会在这里凝结成属于你的星轨地图。",
        zhTW: "每一次靜心抽牌與感悟，都會在這裡凝結成屬於你的星軌地圖。",
        en: "Completed readings and reflections gather here as your personal constellation."
    )
    public static let journalNotePlaceholder = LocalizedText(
        zhCN: "写下此刻的直觉共鸣或后续印证…",
        zhTW: "寫下此刻的直覺共鳴或後續印證…",
        en: "Record personal reflections or synchronicities…"
    )
    public static let settingsTitle = LocalizedText(
        zhCN: "星殿偏好设置",
        zhTW: "星殿偏好設置",
        en: "Sanctuary Preferences"
    )
    public static let languageLabel = LocalizedText(
        zhCN: "界面与牌义语言",
        zhTW: "介面與牌義語言",
        en: "Language"
    )
    public static let themePresetLabel = LocalizedText(
        zhCN: "液态琉璃星色",
        zhTW: "液態琉璃星色",
        en: "Liquid Glass Palette"
    )
    public static let allowReversalsLabel = LocalizedText(
        zhCN: "启用逆位牌解读",
        zhTW: "啟用逆位牌解讀",
        en: "Include Reversed Cards"
    )
    public static let enableHapticsLabel = LocalizedText(
        zhCN: "洗牌与翻牌触感反馈",
        zhTW: "洗牌與翻牌觸感回饋",
        en: "Ritual Haptic Feedback"
    )
}
