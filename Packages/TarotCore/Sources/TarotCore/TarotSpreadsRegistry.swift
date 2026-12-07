import Foundation
import TarotKit

/// Registry of 7 mainstream Tarot spreads with spatial layout coordinates and trilingual guidance.
public enum TarotSpreadsRegistry {
    public static let allSpreads: [TarotSpread] = [
        dailySpread,
        yesNoSpread,
        threeTimeSpread,
        threeMindBodySpiritSpread,
        twoPathsSpread,
        loveVenusSpread,
        celticCrossSpread,
    ]

    public static let spreadsById: [SpreadId: TarotSpread] = {
        Dictionary(
            allSpreads.map { ($0.id, $0) },
            uniquingKeysWith: { _, latest in latest }
        )
    }()

    public static func spread(for id: SpreadId) -> TarotSpread {
        spreadsById[id] ?? dailySpread
    }

    public static func suggestedPrompts(for topic: ReadingTopic, locale: TarotLocale) -> [String] {
        let lists: LocalizedList
        switch topic {
        case .general:
            lists = LocalizedList(
                zhCN: ["宇宙今天最想提醒我的一件事是什么？", "近期我最需要顺应或放下的能量是什么？", "接下来一个月的核心突破口在哪里？"],
                zhTW: ["宇宙今天最想提醒我的一件事是什麼？", "近期我最需要順應或放下的能量是什麼？", "接下來一個月的核心突破口在哪裡？"],
                en: ["What core message should guide me today?", "Which energy should I embrace or release right now?", "Where lies my clearest breakthrough this month?"]
            )
        case .love:
            lists = LocalizedList(
                zhCN: ["我们这段关系接下来的真实走向如何？", "对方内心深处是如何看待我们的连接的？", "我该如何调整状态才能迎来更健康的爱？"],
                zhTW: ["我們這段關係接下來的真實走向如何？", "對方內心深處是如何看待我們的連接的？", "我該如何調整狀態才能迎來更健康的愛？"],
                en: ["How is our connection evolving beneath the surface?", "What does my heart truly need in love right now?", "How can we build deeper harmony together?"]
            )
        case .career:
            lists = LocalizedList(
                zhCN: ["手头这个项目我最该聚焦的关键动作是什么？", "面对新机会与留守现状，哪条路更契合长远发展？", "我该如何突破当前的职场瓶颈？"],
                zhTW: ["手頭這個項目我最該聚焦的關鍵動作是什麼？", "面對新機會與留守現狀，哪條路更契合長遠發展？", "我該如何突破當前的職場瓶頸？"],
                en: ["What decisive move will unlock my current project?", "Which career path aligns best with my long-term growth?", "How can I overcome my present professional plateau?"]
            )
        case .wealth:
            lists = LocalizedList(
                zhCN: ["近期财务规划最需要留意的盲区与机遇是什么？", "我该如何更稳健地提升收入与丰盛感？", "这项投入在长远来看是否值得推进？"],
                zhTW: ["近期財務規劃最需要留意的盲區與機遇是什麼？", "我該如何更穩健地提升收入與豐盛感？", "這項投入在長遠來看是否值得推進？"],
                en: ["What blind spot or opportunity shapes my finances now?", "How can I cultivate steadier abundance?", "Is this financial commitment aligned with long-term value?"]
            )
        case .growth:
            lists = LocalizedList(
                zhCN: ["当下困扰我的情绪背后藏着怎样的成长课题？", "我该如何重新找回身心的平静与直觉力？", "我潜意识里尚未发掘的力量是什么？"],
                zhTW: ["當下困擾我的情緒背後藏著怎樣的成長課題？", "我該如何重新找回身心的平靜與直覺力？", "我潛意識裡尚未發掘的力量是什麼？"],
                en: ["What soul lesson hides inside my current challenge?", "How can I restore inner stillness and intuitive clarity?", "Which dormant strength within me is ready to awaken?"]
            )
        }
        return lists.resolve(locale)
    }

    // MARK: - 1. Daily Oracle (1 Card)
    public static let dailySpread = TarotSpread(
        id: .daily,
        cardCount: 1,
        difficulty: .beginner,
        estimatedMinutes: 1,
        systemImage: "sun.max.fill",
        name: LocalizedText(zhCN: "每日星谕", zhTW: "每日星諭", en: "Daily Oracle"),
        tagline: LocalizedText(zhCN: "1张牌 · 捕捉今日核心能量与行动锚点", zhTW: "1張牌 · 捕捉今日核心能量與行動錨點", en: "1 Card · Capture today's guiding frequency"),
        description: LocalizedText(
            zhCN: "清晨或静心时刻抽取一张专属守护牌，照见今日主导能量、潜在契机与温柔提醒。",
            zhTW: "清晨或靜心時刻抽取一張專屬守護牌，照見今日主導能量、潛在契機與溫柔提醒。",
            en: "Draw a single anchor card to illuminate today's prevailing energy and mindful focus."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "daily_core",
                title: LocalizedText(zhCN: "今日星谕核心", zhTW: "今日星諭核心", en: "Today's Guiding Light"),
                description: LocalizedText(zhCN: "贯穿今日的主导能量与最佳行动姿态", zhTW: "貫穿今日的主導能量與最佳行動姿態", en: "The primary archetype and mindful posture for today"),
                normalizedX: 0.5,
                normalizedY: 0.5
            ),
        ]
    )

    // MARK: - 2. Yes / No Polarity Oracle (1 Card)
    public static let yesNoSpread = TarotSpread(
        id: .yesNo,
        cardCount: 1,
        difficulty: .beginner,
        estimatedMinutes: 1,
        systemImage: "circle.lefthalf.filled.righthalf.striped.horizontal",
        name: LocalizedText(zhCN: "是非直断阵", zhTW: "是非直斷陣", en: "Yes / No Polarity"),
        tagline: LocalizedText(zhCN: "1张牌 · 为明确的是非问题给出倾向直断", zhTW: "1張牌 · 為明確的是非問題給出傾向直斷", en: "1 Card · Clear directional verdict for closed questions"),
        description: LocalizedText(
            zhCN: "针对「该不该推进」「能否顺利达成」等明确是非问题，结合牌面极性与正逆位给出倾向判断与附加条件。",
            zhTW: "針對「該不該推進」「能否順利達成」等明確是非問題，結合牌面極性與正逆位給出傾向判斷與附加條件。",
            en: "Combines intrinsic card polarity and upright/reversed dignity to answer focused Yes/No questions."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "yes_no_verdict",
                title: LocalizedText(zhCN: "是非核心直断", zhTW: "是非核心直斷", en: "Polarity Verdict"),
                description: LocalizedText(zhCN: "揭示事件顺流与否及背后成败关键", zhTW: "揭示事件順流與否及背後成敗關鍵", en: "Directional lean and key condition governing the outcome"),
                normalizedX: 0.5,
                normalizedY: 0.5
            ),
        ]
    )

    // MARK: - 3. Time Flow Three-Card (3 Cards)
    public static let threeTimeSpread = TarotSpread(
        id: .threeTime,
        cardCount: 3,
        difficulty: .beginner,
        estimatedMinutes: 3,
        systemImage: "timeline.selection",
        name: LocalizedText(zhCN: "时间之流圣三角", zhTW: "時間之流聖三角", en: "Time Flow Triad"),
        tagline: LocalizedText(zhCN: "3张牌 · 串联过去成因、当下核心与未来走向", zhTW: "3張牌 · 串聯過去成因、當下核心與未來走向", en: "3 Cards · Past roots, present reality, future trajectory"),
        description: LocalizedText(
            zhCN: "最经典的高频塔罗牌阵，清晰呈现事件从成因积累、现状焦点到自然演进的完整脉络。",
            zhTW: "最經典的高頻塔羅牌陣，清晰呈現事件從成因積累、現狀焦點到自然演進的完整脈絡。",
            en: "The timeless triad tracing how past influences shape present choices and future momentum."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "past",
                title: LocalizedText(zhCN: "过去成因", zhTW: "過去成因", en: "Past Roots"),
                description: LocalizedText(zhCN: "塑造当前局面的前因与背景能量", zhTW: "塑造當前局面的前因與背景能量", en: "Foundational events and energies leading here"),
                normalizedX: 0.18,
                normalizedY: 0.52
            ),
            SpreadPosition(
                index: 1,
                key: "present",
                title: LocalizedText(zhCN: "当下核心", zhTW: "當下核心", en: "Present Core"),
                description: LocalizedText(zhCN: "此刻正在发生的关键焦点与你手中的主动权", zhTW: "此刻正在發生的關鍵焦點與你手中的主動權", en: "Current reality and your immediate leverage"),
                normalizedX: 0.50,
                normalizedY: 0.44
            ),
            SpreadPosition(
                index: 2,
                key: "future",
                title: LocalizedText(zhCN: "未来走向", zhTW: "未來走向", en: "Emerging Future"),
                description: LocalizedText(zhCN: "顺应当前趋势自然演进的方向与启示", zhTW: "順應當前趨勢自然演進的方向與啟示", en: "Where the current trajectory naturally leads"),
                normalizedX: 0.82,
                normalizedY: 0.52
            ),
        ]
    )

    // MARK: - 4. Mind · Body · Spirit (3 Cards)
    public static let threeMindBodySpiritSpread = TarotSpread(
        id: .threeMindBodySpirit,
        cardCount: 3,
        difficulty: .beginner,
        estimatedMinutes: 3,
        systemImage: "sparkles.rectangle.stack.fill",
        name: LocalizedText(zhCN: "身心灵调频阵", zhTW: "身心靈調頻陣", en: "Mind · Body · Spirit"),
        tagline: LocalizedText(zhCN: "3张牌 · 校准思绪、行动与灵性直觉的内在平衡", zhTW: "3張牌 · 校準思緒、行動與靈性直覺的內在平衡", en: "3 Cards · Harmonize mental, physical, and soulful alignment"),
        description: LocalizedText(
            zhCN: "当你感到内耗或迷茫时，从头脑认知、现实身体行动与深层灵性需求三个切面找回内在对齐。",
            zhTW: "當你感到內耗或迷茫時，從頭腦認知、現實身體行動與深層靈性需求三個切面找回內在對齊。",
            en: "Realign thought patterns, grounded bodily energy, and higher spiritual intuition."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "mind",
                title: LocalizedText(zhCN: "心智思绪 · Mind", zhTW: "心智思緒 · Mind", en: "Mind · Clarity"),
                description: LocalizedText(zhCN: "你当前的念头模式与需要厘清的认知", zhTW: "你當前的念頭模式與需要釐清的認知", en: "Current thought patterns and mental focus"),
                normalizedX: 0.20,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 1,
                key: "body",
                title: LocalizedText(zhCN: "现实身心 · Body", zhTW: "現實身心 · Body", en: "Body · Grounding"),
                description: LocalizedText(zhCN: "身体能量状态与现实生活中的落地行动", zhTW: "身體能量狀態與現實生活中的落地行動", en: "Physical vitality and tangible daily habits"),
                normalizedX: 0.50,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 2,
                key: "spirit",
                title: LocalizedText(zhCN: "高我灵性 · Spirit", zhTW: "高我靈性 · Spirit", en: "Spirit · Calling"),
                description: LocalizedText(zhCN: "灵魂深处的真实渴望与更高指引", zhTW: "靈魂深處的真實渴望與更高指引", en: "Deep intuitive longing and higher harmony"),
                normalizedX: 0.80,
                normalizedY: 0.50
            ),
        ]
    )

    // MARK: - 5. Two-Path Choice Spread (5 Cards)
    public static let twoPathsSpread = TarotSpread(
        id: .twoPaths,
        cardCount: 5,
        difficulty: .intermediate,
        estimatedMinutes: 5,
        systemImage: "arrow.triangle.branch",
        name: LocalizedText(zhCN: "二选一抉择阵", zhTW: "二選一抉擇陣", en: "Two-Path Crossroads"),
        tagline: LocalizedText(zhCN: "5张牌 · 平行推演方案 A 与方案 B 的体验与结果", zhTW: "5張牌 · 平行推演方案 A 與方案 B 的體驗與結果", en: "5 Cards · Compare Path A and Path B side by side"),
        description: LocalizedText(
            zhCN: "站在人生或职场的分岔路口，以 V 字对称结构直观对比两条路径各自的过程挑战与远期收获。",
            zhTW: "站在人生或職場的分岔路口，以 V 字對稱結構直觀對比兩條路徑各自的過程挑戰與遠期收穫。",
            en: "Illuminate crossroads decisions by contrasting the journey and outcome of Option A versus Option B."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "chooser_core",
                title: LocalizedText(zhCN: "抉择者立足点", zhTW: "抉擇者立足點", en: "Your Present Stance"),
                description: LocalizedText(zhCN: "你站在岔路口的核心诉求与潜在盲点", zhTW: "你站在岔路口的核心訴求與潛在盲點", en: "Your underlying motivation at the crossroads"),
                normalizedX: 0.50,
                normalizedY: 0.80
            ),
            SpreadPosition(
                index: 1,
                key: "path_a_process",
                title: LocalizedText(zhCN: "方案 A · 推进过程", zhTW: "方案 A · 推進過程", en: "Path A · Experience"),
                description: LocalizedText(zhCN: "选择第一条路后将经历的状态与挑战", zhTW: "選擇第一條路後將經歷的狀態與挑戰", en: "What walking Path A feels like day to day"),
                normalizedX: 0.28,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 2,
                key: "path_a_outcome",
                title: LocalizedText(zhCN: "方案 A · 远期走向", zhTW: "方案 A · 遠期走向", en: "Path A · Outcome"),
                description: LocalizedText(zhCN: "方案 A 自然延伸带来的阶段性结果", zhTW: "方案 A 自然延伸帶來的階段性結果", en: "Where Path A ultimately leads"),
                normalizedX: 0.18,
                normalizedY: 0.20
            ),
            SpreadPosition(
                index: 3,
                key: "path_b_process",
                title: LocalizedText(zhCN: "方案 B · 推进过程", zhTW: "方案 B · 推進過程", en: "Path B · Experience"),
                description: LocalizedText(zhCN: "选择第二条路后将经历的状态与挑战", zhTW: "選擇第二條路後將經歷的狀態與挑戰", en: "What walking Path B feels like day to day"),
                normalizedX: 0.72,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 4,
                key: "path_b_outcome",
                title: LocalizedText(zhCN: "方案 B · 远期走向", zhTW: "方案 B · 遠期走向", en: "Path B · Outcome"),
                description: LocalizedText(zhCN: "方案 B 自然延伸带来的阶段性结果", zhTW: "方案 B 自然延伸帶來的階段性結果", en: "Where Path B ultimately leads"),
                normalizedX: 0.82,
                normalizedY: 0.20
            ),
        ]
    )

    // MARK: - 6. Venus Love Pyramid (5 Cards)
    public static let loveVenusSpread = TarotSpread(
        id: .loveVenus,
        cardCount: 5,
        difficulty: .intermediate,
        estimatedMinutes: 5,
        systemImage: "heart.circle.fill",
        name: LocalizedText(zhCN: "维纳斯之爱金字塔", zhTW: "維納斯之愛金字塔", en: "Venus Love Pyramid"),
        tagline: LocalizedText(zhCN: "5张牌 · 透视双方心意、羁绊现状、卡点与未来", zhTW: "5張牌 · 透視雙方心意、羈絆現狀、卡點與未來", en: "5 Cards · Mutual feelings, bond dynamics, blocks, and future"),
        description: LocalizedText(
            zhCN: "专为亲密关系、暗恋互动或深度合作设计，全方位照见彼此真实心境与升温契机。",
            zhTW: "專為親密關係、暗戀互動或深度合作設計，全方位照見彼此真實心境與升溫契機。",
            en: "Explore romantic or deep interpersonal bonds across mutual hearts, hidden blocks, and shared destiny."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "your_heart",
                title: LocalizedText(zhCN: "你的真实心境", zhTW: "你的真實心境", en: "Your Heart"),
                description: LocalizedText(zhCN: "你在这段连接中的期待、姿态与投射", zhTW: "你在這段連接中的期待、姿態與投射", en: "Your emotional stance and desire"),
                normalizedX: 0.22,
                normalizedY: 0.62
            ),
            SpreadPosition(
                index: 1,
                key: "partner_heart",
                title: LocalizedText(zhCN: "对方内在能量", zhTW: "對方內在能量", en: "Their Energy"),
                description: LocalizedText(zhCN: "对方当下的真实感受或向你靠近的能量", zhTW: "對方當下的真實感受或向你靠近的能量", en: "Partner's or incoming love's emotional frequency"),
                normalizedX: 0.78,
                normalizedY: 0.62
            ),
            SpreadPosition(
                index: 2,
                key: "bond_core",
                title: LocalizedText(zhCN: "关系羁绊核心", zhTW: "關係羈絆核心", en: "Current Bond"),
                description: LocalizedText(zhCN: "两人之间正在流动的主旋律与默契度", zhTW: "兩人之間正在流動的主旋律與默契度", en: "Present chemistry and shared dynamic"),
                normalizedX: 0.50,
                normalizedY: 0.52
            ),
            SpreadPosition(
                index: 3,
                key: "hidden_challenge",
                title: LocalizedText(zhCN: "潜藏卡点课题", zhTW: "潛藏卡點課題", en: "Hidden Friction"),
                description: LocalizedText(zhCN: "需要温柔化解的顾虑、误解或外部阻力", zhTW: "需要溫柔化解的顧慮、誤解或外部阻力", en: "Unspoken obstacle calling for gentle care"),
                normalizedX: 0.50,
                normalizedY: 0.82
            ),
            SpreadPosition(
                index: 4,
                key: "love_future",
                title: LocalizedText(zhCN: "关系未来指引", zhTW: "關係未來指引", en: "Future Horizon"),
                description: LocalizedText(zhCN: "这段感情接下来的演化趋势与幸福建议", zhTW: "這段感情接下來的演化趨勢與幸福建議", en: "Emerging direction and highest relationship guidance"),
                normalizedX: 0.50,
                normalizedY: 0.20
            ),
        ]
    )

    // MARK: - 7. Classical Celtic Cross (10 Cards)
    public static let celticCrossSpread = TarotSpread(
        id: .celticCross,
        cardCount: 10,
        difficulty: .master,
        estimatedMinutes: 10,
        systemImage: "sparkles",
        name: LocalizedText(zhCN: "凯尔特十字秘仪", zhTW: "凱爾特十字秘儀", en: "Celtic Cross"),
        tagline: LocalizedText(zhCN: "10张牌 · 殿堂级全景牌阵，深度剖析重大人生议题", zhTW: "10張牌 · 殿堂級全景牌陣，深度剖析重大人生議題", en: "10 Cards · The grand panoramic spread for major life turning points"),
        description: LocalizedText(
            zhCN: "西方塔罗传统中最具盛名的十牌全景秘仪：左侧十字剖析表象与潜意识交锋，右侧权杖四牌推演内外环境与最终归宿。",
            zhTW: "西方塔羅傳統中最具盛名的十牌全景秘儀：左側十字剖析表象與潛意識交鋒，右側權杖四牌推演內外環境與最終歸宿。",
            en: "The supreme 10-card spread mapping conscious goals, subconscious roots, environmental forces, and culminating destiny."
        ),
        positions: [
            SpreadPosition(
                index: 0, key: "cc_present",
                title: LocalizedText(zhCN: "1 · 核心现状", zhTW: "1 · 核心現狀", en: "1 · Present Core"),
                description: LocalizedText(zhCN: "环绕你的核心议题与当下处境", zhTW: "環繞你的核心議題與當下處境", en: "Central energy surrounding your question"),
                normalizedX: 0.34, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 1, key: "cc_challenge",
                title: LocalizedText(zhCN: "2 · 交锋助力/阻力", zhTW: "2 · 交鋒助力/阻力", en: "2 · Immediate Challenge"),
                description: LocalizedText(zhCN: "横跨核心之上的直接挑战或关键变量", zhTW: "橫跨核心之上的直接挑戰或關鍵變量", en: "Force crossing your path for growth"),
                normalizedX: 0.34, normalizedY: 0.50, isCrossed: true
            ),
            SpreadPosition(
                index: 2, key: "cc_subconscious",
                title: LocalizedText(zhCN: "3 · 潜意识根基", zhTW: "3 · 潛意識根基", en: "3 · Subconscious Root"),
                description: LocalizedText(zhCN: "支撑局面的深层动因与灵魂底色", zhTW: "支撐局面的深層動因與靈魂底色", en: "Deep underlying foundation beneath awareness"),
                normalizedX: 0.34, normalizedY: 0.82
            ),
            SpreadPosition(
                index: 3, key: "cc_past",
                title: LocalizedText(zhCN: "4 · 渐行之过往", zhTW: "4 · 漸行之過往", en: "4 · Recent Past"),
                description: LocalizedText(zhCN: "刚刚退潮却仍留有余波的近期背景", zhTW: "剛剛退潮卻仍留有餘波的近期背景", en: "Receding events shaping today"),
                normalizedX: 0.14, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 4, key: "cc_crown",
                title: LocalizedText(zhCN: "5 · 显意识冠冕", zhTW: "5 · 顯意識冠冕", en: "5 · Conscious Crown"),
                description: LocalizedText(zhCN: "你头脑中明确期盼达成的理想目标", zhTW: "你頭腦中明確期盼達成的理想目標", en: "Conscious aspiration and highest current aim"),
                normalizedX: 0.34, normalizedY: 0.18
            ),
            SpreadPosition(
                index: 5, key: "cc_near_future",
                title: LocalizedText(zhCN: "6 · 临近之未来", zhTW: "6 · 臨近之未來", en: "6 · Near Future"),
                description: LocalizedText(zhCN: "即将迎面走来的下一幕直接变化", zhTW: "即將迎面走來的下一幕直接變化", en: "Next immediate chapter unfolding ahead"),
                normalizedX: 0.54, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 6, key: "cc_self",
                title: LocalizedText(zhCN: "7 · 自我姿态", zhTW: "7 · 自我姿態", en: "7 · Self Attitude"),
                description: LocalizedText(zhCN: "你自身面对局势的心态与可调杠杆", zhTW: "你自身面對局勢的心態與可調槓桿", en: "How you position yourself within the situation"),
                normalizedX: 0.82, normalizedY: 0.86
            ),
            SpreadPosition(
                index: 7, key: "cc_environment",
                title: LocalizedText(zhCN: "8 · 外界环境", zhTW: "8 · 外界環境", en: "8 · External Environment"),
                description: LocalizedText(zhCN: "他人态度、团队氛围与客观外部条件", zhTW: "他人態度、團隊氛圍與客觀外部條件", en: "Surrounding people, climate, and external influences"),
                normalizedX: 0.82, normalizedY: 0.62
            ),
            SpreadPosition(
                index: 8, key: "cc_hopes_fears",
                title: LocalizedText(zhCN: "9 · 希冀与隐忧", zhTW: "9 · 希冀與隱憂", en: "9 · Hopes & Fears"),
                description: LocalizedText(zhCN: "内心既渴望又隐隐担忧的一体两面", zhTW: "內心既渴望又隱隱擔憂的一體兩面", en: "Twin mirror of deepest hope and subtle fear"),
                normalizedX: 0.82, normalizedY: 0.38
            ),
            SpreadPosition(
                index: 9, key: "cc_outcome",
                title: LocalizedText(zhCN: "10 · 终局启示", zhTW: "10 · 終局啟示", en: "10 · Culminating Outcome"),
                description: LocalizedText(zhCN: "汇聚所有内外力量后自然抵达的远期归宿", zhTW: "匯聚所有內外力量後自然抵達的遠期歸宿", en: "Synthesized destination if current energies continue"),
                normalizedX: 0.82, normalizedY: 0.14
            ),
        ],
        reservedMinimumTier: .starlightPlus
    )
}
