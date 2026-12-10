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
        zhCN: "有惑即问 · 点牌即翻，直给清晰结论",
        zhTW: "有惑即問 · 點牌即翻，直給清晰結論",
        en: "Ask Directly · Tap to Flip & Get Clear Answers"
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
    public static let inspirationQuickPickLabel = LocalizedText(
        zhCN: "常见提问灵感（轻触填入）",
        zhTW: "常見提問靈感（輕觸填入）",
        en: "Common Questions (Tap to Fill)"
    )
    public static let sanctuaryInspirationHeader = LocalizedText(
        zhCN: "灵感提问",
        zhTW: "靈感提問",
        en: "Inspirations"
    )
    public static let cycleInspirationsButton = LocalizedText(
        zhCN: "换一组",
        zhTW: "換一組",
        en: "More"
    )
    public static let sanctuaryStartDrawCTA = LocalizedText(
        zhCN: "开启星阵抽牌",
        zhTW: "開啟星陣抽牌",
        en: "Enter Astral Draw"
    )
    public static let sanctuaryExploreSpreadsWhisper = LocalizedText(
        zhCN: "自选经典塔罗牌阵",
        zhTW: "自選經典塔羅牌陣",
        en: "Browse Classic Tarot Spreads"
    )
    public static let compactDepthLabel = LocalizedText(
        zhCN: "解读深度",
        zhTW: "解讀深度",
        en: "Reading Depth"
    )
    public static let exploreClassicSpreadsPrompt = LocalizedText(
        zhCN: "想自选经典塔罗牌阵？前往「塔罗探索」",
        zhTW: "想自選經典塔羅牌陣？前往「塔羅探索」",
        en: "Prefer a classic Tarot spread? Browse in Explore"
    )
    public static let clearQuestionLabel = LocalizedText(
        zhCN: "清空",
        zhTW: "清空",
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
        zhCN: "直觉抽卡",
        zhTW: "直覺抽卡",
        en: "Draw Cards"
    )
    public static let answerRevealStepBadge = LocalizedText(
        zhCN: "直接结论",
        zhTW: "直接結論",
        en: "Direct Verdict"
    )
    public static let reshuffleButton = LocalizedText(
        zhCN: "重新洗牌",
        zhTW: "重新洗牌",
        en: "Reshuffle"
    )
    public static func gachaPromptStepBadge(current: Int, total: Int) -> LocalizedText {
        LocalizedText(
            zhCN: "第 \(current)/\(total) 题 · 点 1 张即翻开存入",
            zhTW: "第 \(current)/\(total) 題 · 點 1 張即翻開存入",
            en: "Prompt \(current)/\(total) · Tap 1 Card to Flip & Lock"
        )
    }
    public static let currentSlotPromptPrefix = LocalizedText(
        zhCN: "点选下方 1 张牌，当即翻开回答：",
        zhTW: "點選下方 1 張牌，當即翻開回答：",
        en: "Tap any card below to flip & answer:"
    )
    public static let justFlippedBadge = LocalizedText(
        zhCN: "已翻开存入",
        zhTW: "已翻開存入",
        en: "Flipped & Saved"
    )
    public static let slotPendingPlaceholder = LocalizedText(
        zhCN: "待翻牌",
        zhTW: "待翻牌",
        en: "Pending"
    )
    public static let inspectCardWikiButton = LocalizedText(
        zhCN: "牌义百科",
        zhTW: "牌義百科",
        en: "Card Wiki"
    )
    public static let deckEditionLabel = LocalizedText(
        zhCN: "塔罗牌组与卡面风格",
        zhTW: "塔羅牌組與卡面風格",
        en: "Tarot Deck & Card Style"
    )
    public static let deckEditionCompactLabel = LocalizedText(
        zhCN: "切换牌组",
        zhTW: "切換牌組",
        en: "Card Deck"
    )
    public static let homeInlineDeckLabel = LocalizedText(
        zhCN: "选择卡组牌面",
        zhTW: "選擇卡組牌面",
        en: "Choose Card Deck"
    )
    public static let homeInlineDeckHint = LocalizedText(
        zhCN: "4 套牌背与卡面即点即换",
        zhTW: "4 套牌背與卡面即點即換",
        en: "4 deck styles · Tap to switch"
    )
    public static let sanctuaryOmniPanHint = LocalizedText(
        zhCN: "上下左右自由拖动 78 张星阵 · 点击卡牌翻开飞入问题组",
        zhTW: "上下左右自由拖動 78 張星陣 · 點擊卡牌翻開飛入問題組",
        en: "Drag 78-card star field in any direction · Tap a card to flip into Question Group"
    )
    public static let questionGroupDockTitle = LocalizedText(
        zhCN: "问题组",
        zhTW: "問題組",
        en: "Question Group"
    )
    public static func questionGroupProgressBadge(answered: Int, total: Int) -> LocalizedText {
        LocalizedText(
            zhCN: "问题组 \(answered)/\(total)",
            zhTW: "問題組 \(answered)/\(total)",
            en: "Questions \(answered)/\(total)"
        )
    }
    public static let centerFlipEnteringGroupBadge = LocalizedText(
        zhCN: "星牌翻开 · 飞入问题组",
        zhTW: "星牌翻開 · 飛入問題組",
        en: "Card Unveiled · Entering Question Group"
    )
    public static let quickDrawCompactButton = LocalizedText(
        zhCN: "快抽",
        zhTW: "快抽",
        en: "Quick"
    )
    public static let altarWhisperHint = LocalizedText(
        zhCN: "轻移星阵 · 凭直觉点选一张牌",
        zhTW: "輕移星陣 · 憑直覺點選一張牌",
        en: "Drift across the stars · Tap one card by intuition"
    )
    public static let altarAllCardsGatheredCrest = LocalizedText(
        zhCN: "星阵已成 · 正在展开解读",
        zhTW: "星陣已成 · 正在展開解讀",
        en: "Constellation Complete · Unveiling Reading"
    )
    public static let altarEnterRevelationCTA = LocalizedText(
        zhCN: "星阵已齐 · 开启解读",
        zhTW: "星陣已齊 · 開啟解讀",
        en: "Cards Aligned · Open Reading"
    )
    public static let deckEditionSectionSubtitle = LocalizedText(
        zhCN: "内置 4 套主流牌组皮肤，78 张牌义互通，可随时切换喜欢的牌背与牌面风格。",
        zhTW: "內置 4 套主流牌組皮膚，78 張牌義互通，可隨時切換喜歡的牌背與牌面風格。",
        en: "4 selectable deck traditions—all 78 meanings stay consistent while card backs & faces transform."
    )
    public static let storyBreakdownHeader = LocalizedText(
        zhCN: "每张牌点出的重点",
        zhTW: "每張牌點出的重點",
        en: "Key Points from Each Card"
    )
    public static let twoPathHeader = LocalizedText(
        zhCN: "两条路直接对比",
        zhTW: "兩條路直接對比",
        en: "Two Paths Side by Side"
    )
    public static let practicalStepsHeader = LocalizedText(
        zhCN: "现在最该做的事",
        zhTW: "現在最該做的事",
        en: "What to Do Next"
    )
    public static let watchOutHeader = LocalizedText(
        zhCN: "避坑与时机",
        zhTW: "避坑與時機",
        en: "Watch-Out & Timing"
    )
    public static let supportingCardsHeader = LocalizedText(
        zhCN: "本次抽到的牌（点牌聚焦 · 可查百科）",
        zhTW: "本次抽到的牌（點牌聚焦 · 可查百科）",
        en: "Drawn Cards (Tap to Focus or Open Wiki)"
    )
    public static let advancedMechanicsToggle = LocalizedText(
        zhCN: "查看传统元素与大阿卡纳统计",
        zhTW: "查看傳統元素與大阿爾克那統計",
        en: "View Traditional Elemental & Arcana Stats"
    )
    public static let askAnotherQuestionButton = LocalizedText(
        zhCN: "再问一个问题",
        zhTW: "再問一個問題",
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
    public static let playgroundTabQuiz = LocalizedText(
        zhCN: "直觉试炼",
        zhTW: "直覺試煉",
        en: "Intuition"
    )
    public static let playgroundTabSpreads = LocalizedText(
        zhCN: "经典牌阵",
        zhTW: "經典牌陣",
        en: "Spreads"
    )
    public static let playgroundTabBirth = LocalizedText(
        zhCN: "本命星牌",
        zhTW: "本命星牌",
        en: "Birth Arcana"
    )
    public static let classicSpreadsSectionSubtitle = LocalizedText(
        zhCN: "按你想解决的问题挑一个牌阵，每点一张牌当即翻开存入。",
        zhTW: "按你想解決的問題挑一個牌陣，每點一張牌當即翻開存入。",
        en: "Pick a spread for your situation—every tap flips and locks a card right away."
    )
    public static let cardTableSwipeHint = LocalizedText(
        zhCN: "左右滑动 78 张牌 · 点任意 1 张当即翻开存入牌槽",
        zhTW: "左右滑動 78 張牌 · 點任意 1 張當即翻開存入牌槽",
        en: "Swipe 78 cards · Tap any card to flip & lock into its slot"
    )
    public static let savedReadingsCountLabel = LocalizedText(
        zhCN: "已存问答",
        zhTW: "已存問答",
        en: "Saved Readings"
    )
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
    public static let fontSizeLabel = LocalizedText(
        zhCN: "界面与阅读字号",
        zhTW: "介面與閱讀字號",
        en: "Font Size"
    )
    public static let fontSizePreviewTitle = LocalizedText(
        zhCN: "星璃塔罗 · 字号实时预览",
        zhTW: "星璃塔羅 · 字號即時預覽",
        en: "Live Typography Preview"
    )
    public static let fontSizePreviewSample = LocalizedText(
        zhCN: "选择最令双眼舒适的字号，全站问答解读、牌义百科与命运手札将同步协调缩放。",
        zhTW: "選擇最令雙眼舒適的字號，全站問答解讀、牌義百科與命運手札將同步協調縮放。",
        en: "Choose the text size most comfortable for your eyes—readings, card meanings, and journal notes scale harmoniously across the app."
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

    // MARK: - Authentication & Account Center (Sign in with Apple + Phone OTP)
    public static let loginPillGuestLabel = LocalizedText(
        zhCN: "登录",
        zhTW: "登入",
        en: "Sign In"
    )
    public static let authWelcomeBadge = LocalizedText(
        zhCN: "账号与星轨守护",
        zhTW: "帳號與星軌守護",
        en: "Account & Constellation Sync"
    )
    public static let authWelcomeTitle = LocalizedText(
        zhCN: "登录星璃塔罗",
        zhTW: "登入星璃塔羅",
        en: "Sign in to Aether Tarot"
    )
    public static let authWelcomeSubtitle = LocalizedText(
        zhCN: "绑定专属账号以跨会话守护你的提问手札、已点亮阿卡纳图鉴与连续占卜记录。",
        zhTW: "綁定專屬帳號以跨會話守護你的提問手札、已點亮阿爾克那圖鑑與連續占卜記錄。",
        en: "Bind your personal account to safeguard your question journal, unlocked Arcana collection, and reading streak."
    )
    public static let signInWithAppleButton = LocalizedText(
        zhCN: "通过 Apple 登录",
        zhTW: "透過 Apple 登入",
        en: "Sign in with Apple"
    )
    public static let authOrPhoneDivider = LocalizedText(
        zhCN: "或使用手机号验证码登录",
        zhTW: "或使用手機號驗證碼登入",
        en: "Or continue with mobile verification"
    )
    public static let phoneInputPlaceholder = LocalizedText(
        zhCN: "输入手机号码",
        zhTW: "輸入手機號碼",
        en: "Mobile phone number"
    )
    public static let otpInputPlaceholder = LocalizedText(
        zhCN: "输入 6 位短信验证码",
        zhTW: "輸入 6 位簡訊驗證碼",
        en: "6-digit verification code"
    )
    public static let sendOTPButton = LocalizedText(
        zhCN: "获取验证码",
        zhTW: "獲取驗證碼",
        en: "Get Code"
    )
    public static func resendOTPCountdown(_ seconds: Int) -> LocalizedText {
        LocalizedText(
            zhCN: "\(seconds)s 后重发",
            zhTW: "\(seconds)s 後重發",
            en: "Resend in \(seconds)s"
        )
    }
    public static func otpSentToPhoneHint(_ maskedPhone: String) -> LocalizedText {
        LocalizedText(
            zhCN: "验证码已发送至 \(maskedPhone)（5 分钟内有效）",
            zhTW: "驗證碼已發送至 \(maskedPhone)（5 分鐘內有效）",
            en: "Verification code sent to \(maskedPhone) (valid for 5 min)"
        )
    }
    public static func betaLocalOTPPreviewHint(_ code: String) -> LocalizedText {
        LocalizedText(
            zhCN: "内测直连验证码：\(code)（接入短信网关后自动切换运营商下发）",
            zhTW: "內測直連驗證碼：\(code)（接入簡訊網關後自動切換電信商下發）",
            en: "Beta instant OTP: \(code) (switches to carrier SMS once gateway URL is set)"
        )
    }
    public static let autofillPreviewOTPButton = LocalizedText(
        zhCN: "一键填入",
        zhTW: "一鍵填入",
        en: "Autofill"
    )
    public static let verifyPhoneSignInButton = LocalizedText(
        zhCN: "手机号登录 / 注册",
        zhTW: "手機號登入 / 註冊",
        en: "Verify & Sign In"
    )
    public static let agreementCheckboxPrefix = LocalizedText(
        zhCN: "我已阅读并同意",
        zhTW: "我已閱讀並同意",
        en: "I have read and agree to the "
    )
    public static let termsOfServiceTitle = LocalizedText(
        zhCN: "《用户服务协议》",
        zhTW: "《用戶服務協議》",
        en: "Terms of Service"
    )
    public static let privacyNoticeTitle = LocalizedText(
        zhCN: "《隐私保护指引》",
        zhTW: "《隱私保護指引》",
        en: "Privacy Notice"
    )
    public static let continueAsGuestButton = LocalizedText(
        zhCN: "暂不登录，先以游客体验",
        zhTW: "暫不登入，先以訪客體驗",
        en: "Continue as Guest for Now"
    )
    public static let accountCenterTitle = LocalizedText(
        zhCN: "个人账号中心",
        zhTW: "個人帳號中心",
        en: "Account Center"
    )
    public static let accountSectionInSettingsTitle = LocalizedText(
        zhCN: "账号与数据守护",
        zhTW: "帳號與資料守護",
        en: "Account & Data Protection"
    )
    public static let guestModeCardTitle = LocalizedText(
        zhCN: "当前为游客体验模式",
        zhTW: "當前為訪客體驗模式",
        en: "Currently in Guest Mode"
    )
    public static let guestModeCardSubtitle = LocalizedText(
        zhCN: "登录 Apple 账号或手机号后，当前游客下的占卜记录将自动合并绑定至你的个人账号。",
        zhTW: "登入 Apple 帳號或手機號後，當前訪客下的占卜記錄將自動合併綁定至你的個人帳號。",
        en: "Sign in with Apple or phone to automatically bind your guest readings to your account."
    )
    public static let accountBoundStatusBadge = LocalizedText(
        zhCN: "已登录 · 数据已绑定守护",
        zhTW: "已登入 · 資料已綁定守護",
        en: "Signed In · Bound & Protected"
    )
    public static let accountDisplayNameLabel = LocalizedText(
        zhCN: "星殿昵称",
        zhTW: "星殿暱稱",
        en: "Display Name"
    )
    public static let saveDisplayNameButton = LocalizedText(
        zhCN: "保存昵称",
        zhTW: "儲存暱稱",
        en: "Save"
    )
    public static let accountStatsReadingsLabel = LocalizedText(
        zhCN: "已存问答",
        zhTW: "已存問答",
        en: "Readings"
    )
    public static let accountStatsUnlockedLabel = LocalizedText(
        zhCN: "点亮星牌",
        zhTW: "點亮星牌",
        en: "Unlocked"
    )
    public static let accountStatsStreakLabel = LocalizedText(
        zhCN: "连续天数",
        zhTW: "連續天數",
        en: "Day Streak"
    )
    public static let signOutButton = LocalizedText(
        zhCN: "退出当前登录",
        zhTW: "登出當前帳號",
        en: "Sign Out"
    )
    public static let deleteAccountButton = LocalizedText(
        zhCN: "注销并永久删除账号数据",
        zhTW: "註銷並永久刪除帳號資料",
        en: "Delete Account & Erase Data"
    )
    public static let deleteAccountConfirmTitle = LocalizedText(
        zhCN: "确认永久注销并删除账号？",
        zhTW: "確認永久註銷並刪除帳號？",
        en: "Permanently Delete Account?"
    )
    public static let deleteAccountConfirmMessage = LocalizedText(
        zhCN: "注销后将立即清除该账号在本机的登录凭证、全部提问占卜手札与图鉴统计记录，且不可恢复。",
        zhTW: "註銷後將立即清除該帳號在本機的登入憑證、全部提問占卜手札與圖鑑統計記錄，且不可恢復。",
        en: "This permanently erases your sign-in credentials, saved question readings, and unlocked Arcana stats on this device."
    )
    public static let confirmDeleteActionLabel = LocalizedText(
        zhCN: "确认永久注销",
        zhTW: "確認永久註銷",
        en: "Delete Permanently"
    )
    public static let cancelActionLabel = LocalizedText(
        zhCN: "取消",
        zhTW: "取消",
        en: "Cancel"
    )
    public static let legalTermsBody = LocalizedText(
        zhCN: "星璃塔罗为您提供日常提问启发、情绪梳理与塔罗文化探索服务。占卜与牌面解读仅供个人生活反思与娱乐参考，不构成医疗、法律、金融投资等专业意见。未满 18 周岁请在监护人指导下使用。",
        zhTW: "星璃塔羅為您提供日常提問啟發、情緒梳理與塔羅文化探索服務。占卜與牌面解讀僅供個人生活反思與娛樂參考，不構成醫療、法律、金融投資等專業意見。未滿 18 週歲請在監護人指導下使用。",
        en: "Aether Tarot provides reflective life guidance, mindfulness prompts, and Tarot exploration. Readings are for personal reflection and entertainment only, and do not constitute medical, legal, or financial advice."
    )
    public static let legalPrivacyBody = LocalizedText(
        zhCN: "我们严格遵循最小必要原则保护您的隐私：Apple 登录与手机号仅用于识别账号身份及绑定您的占卜手札；凭证加密保存在系统钥匙串（Keychain）中。您可随时在「个人账号中心」退出登录，或点击「注销并永久删除账号数据」一键彻底清除全部个人数据。",
        zhTW: "我們嚴格遵循最小必要原則保護您的隱私：Apple 登入與手機號僅用於識別帳號身份及綁定您的占卜手札；憑證加密保存在系統鑰匙圈（Keychain）中。您可隨時在「個人帳號中心」登出，或點擊「註銷並永久刪除帳號資料」一鍵徹底清除全部個人資料。",
        en: "We minimize data collection strictly: Sign in with Apple and phone verification are used solely to identify your account and bind your reading journal. Credentials are stored in the system Keychain, and you can permanently delete your account and data anytime from Account Center."
    )
}
