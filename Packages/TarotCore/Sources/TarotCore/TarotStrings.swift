import Foundation
import TarotKit

/// Centralized trilingual UI copy catalog (`zh-CN`, `zh-TW`, `en`).
/// Copy style: short, plain, concrete. No decorative subtitles, stacked four-character phrases, or mystical filler.
public enum TarotStrings {
    // MARK: - Brand & Navigation Tabs
    public static let appTitle = LocalizedText(
        zhCN: "星璃塔罗",
        zhTW: "星璃塔羅",
        en: "Aether Tarot"
    )

    public static let tabSanctuary = LocalizedText(
        zhCN: "抽牌",
        zhTW: "抽牌",
        en: "Draw"
    )
    public static let tabCompendium = LocalizedText(
        zhCN: "牌义",
        zhTW: "牌義",
        en: "Cards"
    )
    public static let tabPlayground = LocalizedText(
        zhCN: "探索",
        zhTW: "探索",
        en: "Explore"
    )
    public static let tabJournal = LocalizedText(
        zhCN: "记录",
        zhTW: "紀錄",
        en: "Journal"
    )

    // MARK: - Home
    public static let questionConsoleTitle = LocalizedText(
        zhCN: "想问什么？",
        zhTW: "想問什麼？",
        en: "What do you want to ask?"
    )
    public static let inspirationPromptsLabel = LocalizedText(
        zhCN: "常见问题",
        zhTW: "常見問題",
        en: "Common Questions"
    )
    public static let sanctuaryStartDrawCTA = LocalizedText(
        zhCN: "开始抽牌",
        zhTW: "開始抽牌",
        en: "Start Drawing"
    )
    public static let sanctuaryExploreSpreadsWhisper = LocalizedText(
        zhCN: "选其他牌阵",
        zhTW: "選其他牌陣",
        en: "Pick a different spread"
    )
    public static let clearQuestionLabel = LocalizedText(
        zhCN: "清空",
        zhTW: "清空",
        en: "Clear"
    )
    public static let keyboardDoneButton = LocalizedText(
        zhCN: "完成",
        zhTW: "完成",
        en: "Done"
    )
    public static let topicRecommendedSpreadBadge = LocalizedText(
        zhCN: "适合这个主题",
        zhTW: "適合這個主題",
        en: "Good fit"
    )
    public static let dailyDrawTitle = LocalizedText(
        zhCN: "抽今日一张牌",
        zhTW: "抽今日一張牌",
        en: "Today's Card"
    )
    public static let dailyDrawnBadge = LocalizedText(
        zhCN: "今天已抽",
        zhTW: "今天已抽",
        en: "Drawn Today"
    )
    public static let spreadsSectionTitle = LocalizedText(
        zhCN: "选择牌阵",
        zhTW: "選擇牌陣",
        en: "Choose a Spread"
    )
    public static let streakLabel = LocalizedText(
        zhCN: "连续抽牌天数",
        zhTW: "連續抽牌天數",
        en: "Day Streak"
    )
    public static let collectionProgressLabel = LocalizedText(
        zhCN: "已收集",
        zhTW: "已收集",
        en: "Collected"
    )

    /// Card-count chip for the home depth selector, e.g. `1 张`, `3 张`, `5 张`.
    public static func drawCountChip(for depth: ReadingDepthMode) -> LocalizedText {
        let count: Int
        switch depth {
        case .quickOne: count = 1
        case .storyThree: count = 3
        case .deepFive: count = 5
        }
        return LocalizedText(
            zhCN: "\(count) 张",
            zhTW: "\(count) 張",
            en: count == 1 ? "1 card" : "\(count) cards"
        )
    }

    // MARK: - Guided Draw & Answer
    public static let guidedDrawStepBadge = LocalizedText(
        zhCN: "抽牌",
        zhTW: "抽牌",
        en: "Draw"
    )
    public static let answerRevealStepBadge = LocalizedText(
        zhCN: "看结论",
        zhTW: "看結論",
        en: "See Answer"
    )
    public static let reshuffleButton = LocalizedText(
        zhCN: "重新洗牌",
        zhTW: "重新洗牌",
        en: "Reshuffle"
    )
    public static let inspectCardWikiButton = LocalizedText(
        zhCN: "查看牌义",
        zhTW: "查看牌義",
        en: "Card Meaning"
    )
    public static let deckEditionLabel = LocalizedText(
        zhCN: "牌组样式",
        zhTW: "牌組樣式",
        en: "Deck Style"
    )
    public static let quickDrawCompactButton = LocalizedText(
        zhCN: "快抽",
        zhTW: "快抽",
        en: "Quick"
    )
    public static let altarAllCardsGatheredCrest = LocalizedText(
        zhCN: "牌抽完了，正在生成解读",
        zhTW: "牌抽完了，正在產生解讀",
        en: "All cards drawn. Preparing your reading."
    )
    public static let altarEnterRevelationCTA = LocalizedText(
        zhCN: "看解读",
        zhTW: "看解讀",
        en: "See Reading"
    )
    public static let storyBreakdownHeader = LocalizedText(
        zhCN: "每张牌的意思",
        zhTW: "每張牌的意思",
        en: "What Each Card Says"
    )
    public static let twoPathHeader = LocalizedText(
        zhCN: "两条路对比",
        zhTW: "兩條路對比",
        en: "Two Paths Compared"
    )
    public static let practicalStepsHeader = LocalizedText(
        zhCN: "接下来可以做",
        zhTW: "接下來可以做",
        en: "Next Steps"
    )
    public static let watchOutHeader = LocalizedText(
        zhCN: "注意事项",
        zhTW: "注意事項",
        en: "Watch Out For"
    )
    public static let supportingCardsHeader = LocalizedText(
        zhCN: "这次抽到的牌",
        zhTW: "這次抽到的牌",
        en: "Cards Drawn"
    )
    public static let advancedMechanicsToggle = LocalizedText(
        zhCN: "更多细节",
        zhTW: "更多細節",
        en: "More Detail"
    )
    public static let askAnotherQuestionButton = LocalizedText(
        zhCN: "再问一个问题",
        zhTW: "再問一個問題",
        en: "Ask Another Question"
    )
    public static let synthesisSectionTitle = LocalizedText(
        zhCN: "整体看法",
        zhTW: "整體看法",
        en: "Overall View"
    )
    public static let actionAdviceTitle = LocalizedText(
        zhCN: "建议",
        zhTW: "建議",
        en: "Advice"
    )
    public static let saveToJournalButton = LocalizedText(
        zhCN: "存入记录",
        zhTW: "存入紀錄",
        en: "Save to Journal"
    )
    public static let savedBadge = LocalizedText(
        zhCN: "已存入记录",
        zhTW: "已存入紀錄",
        en: "Saved to Journal"
    )

    // MARK: - Ritual Stages
    public static let stageIntention = LocalizedText(
        zhCN: "写下问题",
        zhTW: "寫下問題",
        en: "Question"
    )
    public static let stageShuffle = LocalizedText(
        zhCN: "洗牌切牌",
        zhTW: "洗牌切牌",
        en: "Shuffle & Cut"
    )
    public static let stageFanDraw = LocalizedText(
        zhCN: "抽牌",
        zhTW: "抽牌",
        en: "Draw"
    )
    public static let stageReveal = LocalizedText(
        zhCN: "看解读",
        zhTW: "看解讀",
        en: "Reading"
    )

    public static let beginShuffleButton = LocalizedText(
        zhCN: "开始洗牌",
        zhTW: "開始洗牌",
        en: "Start Shuffling"
    )
    public static let shuffleTapButton = LocalizedText(
        zhCN: "洗一次",
        zhTW: "洗一次",
        en: "Shuffle"
    )
    public static let cutRatioLabel = LocalizedText(
        zhCN: "拖动选切牌的位置",
        zhTW: "拖動選切牌的位置",
        en: "Drag to choose where to cut"
    )
    public static let proceedToDrawButton = LocalizedText(
        zhCN: "开始抽牌",
        zhTW: "開始抽牌",
        en: "Start Drawing"
    )
    public static let quickIntuitionDrawButton = LocalizedText(
        zhCN: "一键抽完",
        zhTW: "一鍵抽完",
        en: "Draw All"
    )
    public static let revealAllButton = LocalizedText(
        zhCN: "全部翻开",
        zhTW: "全部翻開",
        en: "Flip All"
    )

    // MARK: - Compendium
    public static let searchCardsPlaceholder = LocalizedText(
        zhCN: "搜索牌名或关键词",
        zhTW: "搜尋牌名或關鍵詞",
        en: "Search cards or keywords"
    )
    public static let allSuitsFilter = LocalizedText(
        zhCN: "全部",
        zhTW: "全部",
        en: "All"
    )
    public static let affirmationTitle = LocalizedText(
        zhCN: "一句提醒",
        zhTW: "一句提醒",
        en: "Reminder"
    )

    // MARK: - Explore
    public static let playgroundTabQuiz = LocalizedText(
        zhCN: "小测验",
        zhTW: "小測驗",
        en: "Quiz"
    )
    public static let playgroundTabSpreads = LocalizedText(
        zhCN: "牌阵",
        zhTW: "牌陣",
        en: "Spreads"
    )
    public static let playgroundTabBirth = LocalizedText(
        zhCN: "生日牌",
        zhTW: "生日牌",
        en: "Birth Card"
    )
    public static let savedReadingsCountLabel = LocalizedText(
        zhCN: "已存记录",
        zhTW: "已存紀錄",
        en: "Saved"
    )
    public static let birthTarotSectionTitle = LocalizedText(
        zhCN: "生日与今年的牌",
        zhTW: "生日與今年的牌",
        en: "Birthday & This Year"
    )
    public static let birthDatePickerLabel = LocalizedText(
        zhCN: "选择生日",
        zhTW: "選擇生日",
        en: "Birth Date"
    )
    public static let personalityCardTitle = LocalizedText(
        zhCN: "外在性格",
        zhTW: "外在性格",
        en: "Outer Self"
    )
    public static let soulCardTitle = LocalizedText(
        zhCN: "内在性格",
        zhTW: "內在性格",
        en: "Inner Self"
    )
    public static let yearlyCardTitle = LocalizedText(
        zhCN: "今年的牌",
        zhTW: "今年的牌",
        en: "This Year"
    )
    public static let quizSectionTitle = LocalizedText(
        zhCN: "直觉小测验",
        zhTW: "直覺小測驗",
        en: "Intuition Quiz"
    )
    public static let nextQuestionButton = LocalizedText(
        zhCN: "下一题",
        zhTW: "下一題",
        en: "Next"
    )

    // MARK: - Journal & Settings
    public static let emptyJournalTitle = LocalizedText(
        zhCN: "还没有记录",
        zhTW: "還沒有紀錄",
        en: "No records yet"
    )
    public static let emptyJournalSubtitle = LocalizedText(
        zhCN: "抽完一次牌后，结果会自动存在这里。",
        zhTW: "抽完一次牌後，結果會自動存在這裡。",
        en: "Your readings are saved here after each draw."
    )
    public static let journalNotePlaceholder = LocalizedText(
        zhCN: "记一笔",
        zhTW: "記一筆",
        en: "Add Note"
    )
    public static let journalNoteFieldPrompt = LocalizedText(
        zhCN: "想记下什么？（可选）",
        zhTW: "想記下什麼？（可選）",
        en: "Add a note (optional)"
    )
    public static let journalOpenDetailButton = LocalizedText(
        zhCN: "查看详情",
        zhTW: "查看詳情",
        en: "View Details"
    )
    public static let journalDetailTitle = LocalizedText(
        zhCN: "记录详情",
        zhTW: "紀錄詳情",
        en: "Reading Details"
    )
    public static let journalDetailNoteHeader = LocalizedText(
        zhCN: "我的记录",
        zhTW: "我的紀錄",
        en: "My Note"
    )
    /// Estimated duration of a spread, e.g. `约 5 分钟`.
    public static func estimatedMinutesLabel(_ minutes: Int) -> LocalizedText {
        LocalizedText(
            zhCN: "约 \(minutes) 分钟",
            zhTW: "約 \(minutes) 分鐘",
            en: "About \(minutes) min"
        )
    }
    public static let settingsTitle = LocalizedText(
        zhCN: "设置",
        zhTW: "設定",
        en: "Settings"
    )
    public static let languageLabel = LocalizedText(
        zhCN: "语言",
        zhTW: "語言",
        en: "Language"
    )
    public static let fontSizeLabel = LocalizedText(
        zhCN: "字号",
        zhTW: "字號",
        en: "Text Size"
    )
    public static let fontSizePreviewTitle = LocalizedText(
        zhCN: "预览",
        zhTW: "預覽",
        en: "Preview"
    )
    public static let fontSizePreviewSample = LocalizedText(
        zhCN: "这是一段示例文字，用来看字号合不合适。",
        zhTW: "這是一段示例文字，用來看字號合不合適。",
        en: "This is sample text to check the size."
    )
    public static let themePresetLabel = LocalizedText(
        zhCN: "配色",
        zhTW: "配色",
        en: "Color Theme"
    )
    public static let allowReversalsLabel = LocalizedText(
        zhCN: "包含逆位牌",
        zhTW: "包含逆位牌",
        en: "Include Reversed Cards"
    )
    public static let enableHapticsLabel = LocalizedText(
        zhCN: "震动反馈",
        zhTW: "震動回饋",
        en: "Haptic Feedback"
    )
    public static let settingsPrivacyPolicyLink = LocalizedText(
        zhCN: "隐私政策",
        zhTW: "隱私權政策",
        en: "Privacy Policy"
    )
    public static let settingsSupportLink = LocalizedText(
        zhCN: "技术支持",
        zhTW: "技術支援",
        en: "Support"
    )

    // MARK: - Authentication & Account
    public static let loginPillGuestLabel = LocalizedText(
        zhCN: "登录",
        zhTW: "登入",
        en: "Sign In"
    )
    public static let authWelcomeBadge = LocalizedText(
        zhCN: "账号",
        zhTW: "帳號",
        en: "Account"
    )
    public static let authWelcomeTitle = LocalizedText(
        zhCN: "登录星璃塔罗",
        zhTW: "登入星璃塔羅",
        en: "Sign in to Aether Tarot"
    )
    public static let authWelcomeSubtitle = LocalizedText(
        zhCN: "登录后，抽牌记录和图鉴进度会保存在你的账号里。",
        zhTW: "登入後，抽牌紀錄和圖鑑進度會保存在你的帳號裡。",
        en: "Sign in to keep your readings and card collection on your account."
    )
    public static let signInWithAppleButton = LocalizedText(
        zhCN: "通过 Apple 登录",
        zhTW: "透過 Apple 登入",
        en: "Sign in with Apple"
    )
    public static let authOrPhoneDivider = LocalizedText(
        zhCN: "或用手机号登录",
        zhTW: "或用手機號登入",
        en: "Or use your phone number"
    )
    public static let phoneInputPlaceholder = LocalizedText(
        zhCN: "输入手机号",
        zhTW: "輸入手機號",
        en: "Phone number"
    )
    public static let otpInputPlaceholder = LocalizedText(
        zhCN: "6 位验证码",
        zhTW: "6 位驗證碼",
        en: "6-digit code"
    )
    public static let sendOTPButton = LocalizedText(
        zhCN: "获取验证码",
        zhTW: "取得驗證碼",
        en: "Get Code"
    )
    public static func resendOTPCountdown(_ seconds: Int) -> LocalizedText {
        LocalizedText(
            zhCN: "\(seconds) 秒后重发",
            zhTW: "\(seconds) 秒後重發",
            en: "Resend in \(seconds)s"
        )
    }
    public static func otpSentToPhoneHint(_ maskedPhone: String) -> LocalizedText {
        LocalizedText(
            zhCN: "验证码已发到 \(maskedPhone)，5 分钟内有效。",
            zhTW: "驗證碼已發送到 \(maskedPhone)，5 分鐘內有效。",
            en: "Code sent to \(maskedPhone). Valid for 5 minutes."
        )
    }
    public static func betaLocalOTPPreviewHint(_ code: String) -> LocalizedText {
        LocalizedText(
            zhCN: "测试验证码：\(code)",
            zhTW: "測試驗證碼：\(code)",
            en: "Test code: \(code)"
        )
    }
    public static let autofillPreviewOTPButton = LocalizedText(
        zhCN: "自动填入",
        zhTW: "自動填入",
        en: "Autofill"
    )
    public static let verifyPhoneSignInButton = LocalizedText(
        zhCN: "登录或注册",
        zhTW: "登入或註冊",
        en: "Sign In or Sign Up"
    )
    public static let agreementCheckboxPrefix = LocalizedText(
        zhCN: "我已阅读并同意",
        zhTW: "我已閱讀並同意",
        en: "I have read and agree to the "
    )
    public static let termsOfServiceTitle = LocalizedText(
        zhCN: "《用户服务协议》",
        zhTW: "《使用者服務條款》",
        en: "Terms of Service"
    )
    public static let privacyNoticeTitle = LocalizedText(
        zhCN: "《隐私政策》",
        zhTW: "《隱私權政策》",
        en: "Privacy Policy"
    )
    public static let continueAsGuestButton = LocalizedText(
        zhCN: "先不登录，以游客身份继续",
        zhTW: "先不登入，以訪客身分繼續",
        en: "Continue as Guest"
    )
    public static let accountCenterTitle = LocalizedText(
        zhCN: "账号",
        zhTW: "帳號",
        en: "Account"
    )
    public static let accountSectionInSettingsTitle = LocalizedText(
        zhCN: "账号与数据",
        zhTW: "帳號與資料",
        en: "Account & Data"
    )
    public static let guestModeCardTitle = LocalizedText(
        zhCN: "你目前是游客",
        zhTW: "你目前是訪客",
        en: "You're using Guest mode"
    )
    public static let guestModeCardSubtitle = LocalizedText(
        zhCN: "登录后，游客时的抽牌记录会一并保存到账号。",
        zhTW: "登入後，訪客時的抽牌紀錄會一併保存到帳號。",
        en: "Sign in to save the readings you made as a guest to your account."
    )
    public static let accountBoundStatusBadge = LocalizedText(
        zhCN: "已登录，数据已保存",
        zhTW: "已登入，資料已保存",
        en: "Signed in, data saved"
    )
    public static let accountDisplayNameLabel = LocalizedText(
        zhCN: "昵称",
        zhTW: "暱稱",
        en: "Nickname"
    )
    public static let saveDisplayNameButton = LocalizedText(
        zhCN: "保存",
        zhTW: "儲存",
        en: "Save"
    )
    public static let accountStatsReadingsLabel = LocalizedText(
        zhCN: "记录",
        zhTW: "紀錄",
        en: "Records"
    )
    public static let accountStatsUnlockedLabel = LocalizedText(
        zhCN: "已收集",
        zhTW: "已收集",
        en: "Collected"
    )
    public static let accountStatsStreakLabel = LocalizedText(
        zhCN: "连续天数",
        zhTW: "連續天數",
        en: "Day Streak"
    )
    public static let signOutButton = LocalizedText(
        zhCN: "退出登录",
        zhTW: "登出",
        en: "Sign Out"
    )
    public static let deleteAccountButton = LocalizedText(
        zhCN: "删除账号",
        zhTW: "刪除帳號",
        en: "Delete Account"
    )
    public static let deleteAccountConfirmTitle = LocalizedText(
        zhCN: "删除账号？",
        zhTW: "刪除帳號？",
        en: "Delete Account?"
    )
    public static let deleteAccountConfirmMessage = LocalizedText(
        zhCN: "删除后，这台设备上的账号、记录和图鉴进度都会清空，无法恢复。",
        zhTW: "刪除後，這台裝置上的帳號、紀錄和圖鑑進度都會清空，無法復原。",
        en: "This deletes your account, records, and collection progress on this device. It can't be undone."
    )
    public static let confirmDeleteActionLabel = LocalizedText(
        zhCN: "删除",
        zhTW: "刪除",
        en: "Delete"
    )
    public static let cancelActionLabel = LocalizedText(
        zhCN: "取消",
        zhTW: "取消",
        en: "Cancel"
    )
    // Legal body copy is intentionally unchanged (policy text, not marketing copy).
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

/// External links shown in Settings and the sign-in legal sheets.
public enum TarotLegalLinks {
    public static let privacyPolicyURLString = "https://cosinec.github.io/tarot-apple/privacy/"
    public static let supportURLString = "https://cosinec.github.io/tarot-apple/support/"

    public static var privacyPolicyURL: URL? { URL(string: privacyPolicyURLString) }
    public static var supportURL: URL? { URL(string: supportURLString) }
}
