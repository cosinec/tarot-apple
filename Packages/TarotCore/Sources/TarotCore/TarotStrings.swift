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
        zhCN: "说出你关心的问题 · 凭直觉抽牌获知清晰答案",
        zhTW: "說出你關心的問題 · 憑直覺抽牌獲知清晰答案",
        en: "Ask What Matters · Draw Intuitively for Clear Answers"
    )

    public static let tabSanctuary = LocalizedText(
        zhCN: "问卜解惑",
        zhTW: "問卜解惑",
        en: "Ask Tarot"
    )
    public static let tabCompendium = LocalizedText(
        zhCN: "牌义图鉴",
        zhTW: "牌義圖鑑",
        en: "Card Guide"
    )
    public static let tabPlayground = LocalizedText(
        zhCN: "塔罗探索",
        zhTW: "塔羅探索",
        en: "Explore"
    )
    public static let tabJournal = LocalizedText(
        zhCN: "问答手札",
        zhTW: "問答手札",
        en: "Journal"
    )

    // MARK: - Question-First Home Divination Console
    public static let questionConsoleTitle = LocalizedText(
        zhCN: "此刻，你最想问什么？",
        zhTW: "此刻，你最想問什麼？",
        en: "What Would You Like to Ask Now?"
    )
    public static let questionConsoleSubtitle = LocalizedText(
        zhCN: "无需任何塔罗基础——选一个方向或直接写下困惑，系统会自动匹配最合适的抽牌方式并给出直白解答。",
        zhTW: "無需任何塔羅基礎——選一個方向或直接寫下困惑，系統會自動匹配最合適的抽牌方式並給出直白解答。",
        en: "Zero Tarot experience needed—pick a topic or write your question, draw cards intuitively, and get a plain-language answer."
    )
    public static let stepOneTopicLabel = LocalizedText(
        zhCN: "1 · 选择你关心的领域",
        zhTW: "1 · 選擇你關心的領域",
        en: "1 · Pick Your Focus Area"
    )
    public static let stepTwoQuestionLabel = LocalizedText(
        zhCN: "2 · 点选常见提问，或直接输入你的问题",
        zhTW: "2 · 點選常見提問，或直接輸入你的問題",
        en: "2 · Tap a Common Question or Write Your Own"
    )
    public static let stepThreeDepthLabel = LocalizedText(
        zhCN: "3 · 抽牌深度（已按你的问题智能推荐）",
        zhTW: "3 · 抽牌深度（已按你的問題智能推薦）",
        en: "3 · Reading Depth (Auto-Matched to Your Question)"
    )
    public static let autoRecommendedBadge = LocalizedText(
        zhCN: "智能匹配",
        zhTW: "智能匹配",
        en: "Smart Match"
    )
    public static let clearQuestionLabel = LocalizedText(
        zhCN: "清空重写",
        zhTW: "清空重寫",
        en: "Clear"
    )
    public static let keyboardDoneButton = LocalizedText(
        zhCN: "完成输入",
        zhTW: "完成輸入",
        en: "Done"
    )
    public static let startQuestionDrawButton = LocalizedText(
        zhCN: "带着这个问题去抽牌",
        zhTW: "帶著這個問題去抽牌",
        en: "Draw Cards for My Question"
    )
    public static let classicSpreadsDisclosureTitle = LocalizedText(
        zhCN: "进阶玩法 · 自选经典塔罗牌阵",
        zhTW: "進階玩法 · 自選經典塔羅牌陣",
        en: "Classic Tarot Spreads (Optional)"
    )
    public static let topicRecommendedSpreadBadge = LocalizedText(
        zhCN: "契合当前主题",
        zhTW: "契合當前主題",
        en: "Fits Topic"
    )

    // MARK: - Guided Card Table & Direct Answer Report
    public static let guidedDrawStepBadge = LocalizedText(
        zhCN: "直觉选牌",
        zhTW: "直覺選牌",
        en: "Pick Cards"
    )
    public static let answerRevealStepBadge = LocalizedText(
        zhCN: "问题解答",
        zhTW: "問題解答",
        en: "Your Answer"
    )
    public static let reshuffleButton = LocalizedText(
        zhCN: "重新洗牌",
        zhTW: "重新洗牌",
        en: "Reshuffle"
    )
    public static let currentSlotPromptPrefix = LocalizedText(
        zhCN: "请凭第一直觉点选一张牌，用于解答：",
        zhTW: "請憑第一直覺點選一張牌，用於解答：",
        en: "Follow your first instinct and tap a card for:"
    )
    public static let yourQuestionHeader = LocalizedText(
        zhCN: "你关心的问题",
        zhTW: "你關心的問題",
        en: "Your Question"
    )
    public static let directAnswerHeader = LocalizedText(
        zhCN: "针对你问题的直接回答",
        zhTW: "針對你問題的直接回答",
        en: "Direct Answer to Your Question"
    )
    public static let storyBreakdownHeader = LocalizedText(
        zhCN: "来龙去脉与关键脉络",
        zhTW: "來龍去脈與關鍵脈絡",
        en: "How the Cards Answer Step by Step"
    )
    public static let twoPathHeader = LocalizedText(
        zhCN: "双方案得失对比",
        zhTW: "雙方案得失對比",
        en: "Option A vs. Option B Comparison"
    )
    public static let practicalStepsHeader = LocalizedText(
        zhCN: "接下来最值得做的行动",
        zhTW: "接下來最值得做的行動",
        en: "Recommended Next Steps"
    )
    public static let watchOutHeader = LocalizedText(
        zhCN: "避坑与节奏提醒",
        zhTW: "避坑與節奏提醒",
        en: "Blind Spot & Timing"
    )
    public static let supportingCardsHeader = LocalizedText(
        zhCN: "你抽到的牌面详解（点击牌面可看百科）",
        zhTW: "你抽到的牌面詳解（點擊牌面可看百科）",
        en: "Your Drawn Cards Explained (Tap Any Card to Study)"
    )
    public static let advancedMechanicsToggle = LocalizedText(
        zhCN: "展开专业塔罗元素与大阿卡纳分析",
        zhTW: "展開專業塔羅元素與大阿爾克那分析",
        en: "Show Traditional Tarot Elemental & Arcana Mechanics"
    )
    public static let askAnotherQuestionButton = LocalizedText(
        zhCN: "完成并再问一个问题",
        zhTW: "完成並再問一個問題",
        en: "Ask Another Question"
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
