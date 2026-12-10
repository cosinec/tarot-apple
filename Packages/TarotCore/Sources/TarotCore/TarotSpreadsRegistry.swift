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
        QuestionDivinationAdvisor.presetQuestions(for: topic).map { $0.question.resolve(locale) }
    }

    // MARK: - 1. Daily Oracle (1 Card)
    public static let dailySpread = TarotSpread(
        id: .daily,
        cardCount: 1,
        difficulty: .beginner,
        estimatedMinutes: 1,
        systemImage: "sun.max.fill",
        name: LocalizedText(zhCN: "每日一牌", zhTW: "每日一牌", en: "Daily Focus"),
        tagline: LocalizedText(zhCN: "1张牌 · 一句话看清今天重点抓什么、避什么坑", zhTW: "1張牌 · 一句話看清今天重點抓什麼、避什麼坑", en: "1 Card · One clear takeaway for today's focus & pitfall"),
        description: LocalizedText(
            zhCN: "不用想复杂问题，抽 1 张直接看今天整体顺不顺、精力最该放哪件事上。",
            zhTW: "不用想複雜問題，抽 1 張直接看今天整體順不順、精力最該放哪件事上。",
            en: "Draw a single card to see today's main momentum, top priority, and one thing to watch."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "daily_core",
                title: LocalizedText(zhCN: "今日重点", zhTW: "今日重點", en: "Today's Focus"),
                description: LocalizedText(zhCN: "今天最核心的状态与最管用的做法", zhTW: "今天最核心的狀態與最管用的做法", en: "Today's main takeaway and best practical move"),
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
        name: LocalizedText(zhCN: "是非速断阵", zhTW: "是非速斷陣", en: "Yes / No Verdict"),
        tagline: LocalizedText(zhCN: "1张牌 · 能成还是不能成、该冲还是先缓一缓", zhTW: "1張牌 · 能成還是不能成、該衝還是先緩一緩", en: "1 Card · Direct green-light or hold-back verdict"),
        description: LocalizedText(
            zhCN: "专答「能不能过」「该不该做」「会不会成」这类是非题，直接给明确倾向和前提条件。",
            zhTW: "專答「能不能過」「該不該做」「會不會成」這類是非題，直接給明確傾向和前提條件。",
            en: "Built for clear Yes/No questions—gives an immediate lean and the condition that decides it."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "yes_no_verdict",
                title: LocalizedText(zhCN: "直接结论", zhTW: "直接結論", en: "Direct Verdict"),
                description: LocalizedText(zhCN: "这件事成算大不大、关键卡在哪个条件", zhTW: "這件事成算大不大、關鍵卡在哪個條件", en: "Whether odds favor you and what condition matters most"),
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
        name: LocalizedText(zhCN: "来龙去脉三牌阵", zhTW: "來龍去脈三牌陣", en: "Past · Now · Next"),
        tagline: LocalizedText(zhCN: "3张牌 · 为什么走到这步、眼下关键在哪、最后结果如何", zhTW: "3張牌 · 為什麼走到這步、眼下關鍵在哪、最後結果如何", en: "3 Cards · How it started, what matters now, where it lands"),
        description: LocalizedText(
            zhCN: "最实用好懂的万用 3 张牌：按起因、现状抓手、后续结果三步把一件事讲清楚。",
            zhTW: "最實用好懂的萬用 3 張牌：按起因、現狀抓手、後續結果三步把一件事講清楚。",
            en: "The clearest all-purpose 3-card spread: root cause, your current lever, and likely outcome."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "past",
                title: LocalizedText(zhCN: "事情起因", zhTW: "事情起因", en: "How It Started"),
                description: LocalizedText(zhCN: "造成今天局面的真正前因", zhTW: "造成今天局面的真正前因", en: "What actually led to the current situation"),
                normalizedX: 0.18,
                normalizedY: 0.52
            ),
            SpreadPosition(
                index: 1,
                key: "present",
                title: LocalizedText(zhCN: "眼下关键", zhTW: "眼下關鍵", en: "Key Right Now"),
                description: LocalizedText(zhCN: "现在最核心的矛盾和你手里的主动权", zhTW: "現在最核心的矛盾和你手裡的主動權", en: "The main issue right now and what you control"),
                normalizedX: 0.50,
                normalizedY: 0.44
            ),
            SpreadPosition(
                index: 2,
                key: "future",
                title: LocalizedText(zhCN: "后续结果", zhTW: "後續結果", en: "Likely Outcome"),
                description: LocalizedText(zhCN: "照目前趋势发展下去的最终走向", zhTW: "照目前趨勢發展下去的最終走向", en: "Where things naturally head from here"),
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
        name: LocalizedText(zhCN: "解内耗三牌阵", zhTW: "解內耗三牌陣", en: "Head · Action · Heart"),
        tagline: LocalizedText(zhCN: "3张牌 · 拆开脑子纠结的、实际该做的、心里真正要的", zhTW: "3張牌 · 拆開腦子糾結的、實際該做的、心裡真正要的", en: "3 Cards · Separate overthinking, real action, and true desire"),
        description: LocalizedText(
            zhCN: "想太多、睡不好或拿不定主意时用：帮你分清哪些是瞎焦虑，现实里第一步该干嘛。",
            zhTW: "想太多、睡不好或拿不定主意時用：幫你分清哪些是瞎焦慮，現實裡第一步該幹嘛。",
            en: "Best when overthinking—separates mental noise from concrete action and what you truly want."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "mind",
                title: LocalizedText(zhCN: "脑子里的纠结", zhTW: "腦子裡的糾結", en: "Mental Knot"),
                description: LocalizedText(zhCN: "你现在反复多想或卡住的念头", zhTW: "你現在反覆多想或卡住的念頭", en: "What your mind keeps looping on"),
                normalizedX: 0.20,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 1,
                key: "body",
                title: LocalizedText(zhCN: "现实该做的事", zhTW: "現實該做的事", en: "Concrete Move"),
                description: LocalizedText(zhCN: "落到日常生活里最管用的实际行动", zhTW: "落到日常生活裡最管用的實際行動", en: "The most effective practical step in daily life"),
                normalizedX: 0.50,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 2,
                key: "spirit",
                title: LocalizedText(zhCN: "心里真正要的", zhTW: "心裡真正要的", en: "True Desire"),
                description: LocalizedText(zhCN: "抛开顾虑后你内心真正认准的答案", zhTW: "拋開顧慮後你內心真正認準的答案", en: "What your heart actually wants beneath the noise"),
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
        name: LocalizedText(zhCN: "二选一对比阵", zhTW: "二選一對比陣", en: "Two-Path Decision"),
        tagline: LocalizedText(zhCN: "5张牌 · 两条路摆上台面，直接比过程和结果", zhTW: "5張牌 · 兩條路擺上檯面，直接比過程和結果", en: "5 Cards · Compare both paths side by side—process and final payoff"),
        description: LocalizedText(
            zhCN: "纠结跳槽还是留下、主动还是放弃时专用：把两条路走起来累不累、结局好不好一次比清楚。",
            zhTW: "糾結跳槽還是留下、主動還是放棄時專用：把兩條路走起來累不累、結局好不好一次比清楚。",
            en: "Built for crossroads choices—compares the day-to-day reality and final payoff of both paths."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "chooser_core",
                title: LocalizedText(zhCN: "你的真实诉求", zhTW: "你的真實訴求", en: "Your Core Need"),
                description: LocalizedText(zhCN: "做这个决定时你最不能委屈的底线", zhTW: "做這個決定時你最不能委屈的底線", en: "What matters most to you at this crossroads"),
                normalizedX: 0.50,
                normalizedY: 0.80
            ),
            SpreadPosition(
                index: 1,
                key: "path_a_process",
                title: LocalizedText(zhCN: "选 A 的过程", zhTW: "選 A 的過程", en: "Path A · Process"),
                description: LocalizedText(zhCN: "走方案 A 这一路会遇到的真实体验", zhTW: "走方案 A 這一路會遇到的真實體驗", en: "What walking Option A actually feels like"),
                normalizedX: 0.28,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 2,
                key: "path_a_outcome",
                title: LocalizedText(zhCN: "选 A 的结果", zhTW: "選 A 的結果", en: "Path A · Result"),
                description: LocalizedText(zhCN: "走方案 A 最后能拿到的实际结局", zhTW: "走方案 A 最後能拿到的實際結局", en: "Where Option A ultimately lands"),
                normalizedX: 0.18,
                normalizedY: 0.20
            ),
            SpreadPosition(
                index: 3,
                key: "path_b_process",
                title: LocalizedText(zhCN: "选 B 的过程", zhTW: "選 B 的過程", en: "Path B · Process"),
                description: LocalizedText(zhCN: "走方案 B 这一路会遇到的真实体验", zhTW: "走方案 B 這一路會遇到的真實體驗", en: "What walking Option B actually feels like"),
                normalizedX: 0.72,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 4,
                key: "path_b_outcome",
                title: LocalizedText(zhCN: "选 B 的结果", zhTW: "選 B 的結果", en: "Path B · Result"),
                description: LocalizedText(zhCN: "走方案 B 最后能拿到的实际结局", zhTW: "走方案 B 最後能拿到的實際結局", en: "Where Option B ultimately lands"),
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
        name: LocalizedText(zhCN: "关系透视五牌阵", zhTW: "關係透視五牌陣", en: "Relationship Mirror"),
        tagline: LocalizedText(zhCN: "5张牌 · 你的状态、TA 的真心、两人卡点和最终走向", zhTW: "5張牌 · 你的狀態、TA 的真心、兩人卡點和最終走向", en: "5 Cards · Your side, their true feelings, friction, and future"),
        description: LocalizedText(
            zhCN: "暧昧、恋爱、冷战或深度合作都能用：不猜谜，直接摊开双方真实想法和能不能往下走。",
            zhTW: "曖昧、戀愛、冷戰或深度合作都能用：不猜謎，直接攤開雙方真實想法和能不能往下走。",
            en: "For crushes, partners, or close bonds—lays out both sides' true feelings, hidden blocks, and outcome."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "your_heart",
                title: LocalizedText(zhCN: "你的真实状态", zhTW: "你的真實狀態", en: "Your Stance"),
                description: LocalizedText(zhCN: "你在这段关系里的真实投入与顾虑", zhTW: "你在這段關係裡的真實投入與顧慮", en: "How you are showing up emotionally"),
                normalizedX: 0.22,
                normalizedY: 0.62
            ),
            SpreadPosition(
                index: 1,
                key: "partner_heart",
                title: LocalizedText(zhCN: "TA 的真实想法", zhTW: "TA 的真實想法", en: "Their True View"),
                description: LocalizedText(zhCN: "对方心里目前对你的真实态度", zhTW: "對方心裡目前對你的真實態度", en: "What the other person genuinely feels right now"),
                normalizedX: 0.78,
                normalizedY: 0.62
            ),
            SpreadPosition(
                index: 2,
                key: "bond_core",
                title: LocalizedText(zhCN: "两人当前默契", zhTW: "兩人當前默契", en: "Current Chemistry"),
                description: LocalizedText(zhCN: "你们现在真实的相处氛围与距离", zhTW: "你們現在真實的相處氛圍與距離", en: "The actual dynamic between you two today"),
                normalizedX: 0.50,
                normalizedY: 0.52
            ),
            SpreadPosition(
                index: 3,
                key: "hidden_challenge",
                title: LocalizedText(zhCN: "核心卡点", zhTW: "核心卡點", en: "Main Block"),
                description: LocalizedText(zhCN: "挡在你们之间最需要解开的疙瘩", zhTW: "擋在你們之間最需要解開的疙瘩", en: "The unspoken issue holding the bond back"),
                normalizedX: 0.50,
                normalizedY: 0.82
            ),
            SpreadPosition(
                index: 4,
                key: "love_future",
                title: LocalizedText(zhCN: "关系接下来结果", zhTW: "關係接下來結果", en: "Where It Goes"),
                description: LocalizedText(zhCN: "这段关系接下来最可能的发展落点", zhTW: "這段關係接下來最可能的發展落點", en: "Where this relationship is realistically headed"),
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
        name: LocalizedText(zhCN: "凯尔特十字全景阵", zhTW: "凱爾特十字全景陣", en: "Celtic Cross"),
        tagline: LocalizedText(zhCN: "10张牌 · 遇到人生大事，把现状、阻力、环境与结局一次拆透", zhTW: "10張牌 · 遇到人生大事，把現狀、阻力、環境與結局一次拆透", en: "10 Cards · Complete deep-dive into stakes, blocks, people, and outcome"),
        description: LocalizedText(
            zhCN: "塔罗里最完整的 10 张深度牌阵：适合换赛道、重大合作或复杂困局，把明面和暗处的因素全部摆清。",
            zhTW: "塔羅裡最完整的 10 張深度牌陣：適合換賽道、重大合作或複雜困局，把明面和暗處的因素全部擺清。",
            en: "The classic 10-card deep dive for major turning points—maps hidden roots, outside forces, and final outcome."
        ),
        positions: [
            SpreadPosition(
                index: 0, key: "cc_present",
                title: LocalizedText(zhCN: "1 · 眼下处境", zhTW: "1 · 眼下處境", en: "1 · Current Situation"),
                description: LocalizedText(zhCN: "这件事现在最核心的真实状况", zhTW: "這件事現在最核心的真實狀況", en: "What is actually happening right now"),
                normalizedX: 0.34, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 1, key: "cc_challenge",
                title: LocalizedText(zhCN: "2 · 直接阻力/变量", zhTW: "2 · 直接阻力/變量", en: "2 · Main Obstacle"),
                description: LocalizedText(zhCN: "眼前最直接挡路或决定成败的变量", zhTW: "眼前最直接擋路或決定成敗的變量", en: "The immediate hurdle or decisive factor"),
                normalizedX: 0.34, normalizedY: 0.50, isCrossed: true
            ),
            SpreadPosition(
                index: 2, key: "cc_subconscious",
                title: LocalizedText(zhCN: "3 · 深层根源", zhTW: "3 · 深層根源", en: "3 · Hidden Root"),
                description: LocalizedText(zhCN: "表面之下真正推着事情走的原因", zhTW: "表面之下真正推著事情走的原因", en: "The deeper cause beneath the surface"),
                normalizedX: 0.34, normalizedY: 0.82
            ),
            SpreadPosition(
                index: 3, key: "cc_past",
                title: LocalizedText(zhCN: "4 · 近期前因", zhTW: "4 · 近期前因", en: "4 · Recent Past"),
                description: LocalizedText(zhCN: "刚发生不久、还在起作用的背景", zhTW: "剛發生不久、還在起作用的背景", en: "Recent events still shaping today"),
                normalizedX: 0.14, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 4, key: "cc_crown",
                title: LocalizedText(zhCN: "5 · 你期待的目标", zhTW: "5 · 你期待的目標", en: "5 · Desired Goal"),
                description: LocalizedText(zhCN: "你明面上最想拿到的理想结果", zhTW: "你明面上最想拿到的理想結果", en: "The best outcome you are aiming for"),
                normalizedX: 0.34, normalizedY: 0.18
            ),
            SpreadPosition(
                index: 5, key: "cc_near_future",
                title: LocalizedText(zhCN: "6 · 下一步变化", zhTW: "6 · 下一步變化", en: "6 · Next Shift"),
                description: LocalizedText(zhCN: "很快就会迎面发生的近期新动向", zhTW: "很快就會迎面發生的近期新動向", en: "What is about to happen next"),
                normalizedX: 0.54, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 6, key: "cc_self",
                title: LocalizedText(zhCN: "7 · 你的应对姿态", zhTW: "7 · 你的應對姿態", en: "7 · Your Stance"),
                description: LocalizedText(zhCN: "你目前的心态和手里能调动的筹码", zhTW: "你目前的心態和手裡能調動的籌碼", en: "How you are handling the situation"),
                normalizedX: 0.82, normalizedY: 0.86
            ),
            SpreadPosition(
                index: 7, key: "cc_environment",
                title: LocalizedText(zhCN: "8 · 周围人与环境", zhTW: "8 · 周圍人與環境", en: "8 · Outside Forces"),
                description: LocalizedText(zhCN: "身边人态度、团队氛围与客观条件", zhTW: "身邊人態度、團隊氛圍與客觀條件", en: "Other people's attitudes and external conditions"),
                normalizedX: 0.82, normalizedY: 0.62
            ),
            SpreadPosition(
                index: 8, key: "cc_hopes_fears",
                title: LocalizedText(zhCN: "9 · 期待与顾虑", zhTW: "9 · 期待與顧慮", en: "9 · Hopes & Worries"),
                description: LocalizedText(zhCN: "你心里既盼望又怕落空的关键点", zhTW: "你心裡既盼望又怕落空的關鍵點", en: "What you hope for and quietly worry about"),
                normalizedX: 0.82, normalizedY: 0.38
            ),
            SpreadPosition(
                index: 9, key: "cc_outcome",
                title: LocalizedText(zhCN: "10 · 最终结局", zhTW: "10 · 最終結局", en: "10 · Final Outcome"),
                description: LocalizedText(zhCN: "所有因素合在一起后最可能的最终结果", zhTW: "所有因素合在一起後最可能的最終結果", en: "Where everything lands if current trends hold"),
                normalizedX: 0.82, normalizedY: 0.14
            ),
        ],
        reservedMinimumTier: .starlightPlus
    )
}
