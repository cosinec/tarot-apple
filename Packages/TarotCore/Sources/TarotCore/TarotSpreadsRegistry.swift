import Foundation
import TarotKit

/// Registry of the 8 Tarot spreads with spatial layout coordinates and trilingual guidance.
public enum TarotSpreadsRegistry {
    public static let allSpreads: [TarotSpread] = [
        dailySpread,
        yesNoSpread,
        threeTimeSpread,
        threeMindBodySpiritSpread,
        twoPathsSpread,
        fiveGeneralSpread,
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

    // MARK: - 1. Daily Card (1 Card)
    public static let dailySpread = TarotSpread(
        id: .daily,
        cardCount: 1,
        difficulty: .beginner,
        estimatedMinutes: 1,
        systemImage: "sun.max.fill",
        name: LocalizedText(zhCN: "每日一牌", zhTW: "每日一牌", en: "Daily Card"),
        tagline: LocalizedText(zhCN: "抽 1 张牌，看今天重点抓什么、要避开什么", zhTW: "抽 1 張牌，看今天重點抓什麼、要避開什麼", en: "One card: today's focus and what to avoid"),
        description: LocalizedText(
            zhCN: "不想想太多，抽 1 张看今天整体顺不顺，精力该放在哪件事上。",
            zhTW: "不想想太多，抽 1 張看今天整體順不順，精力該放在哪件事上。",
            en: "Draw one card to see how today looks and where to put your energy."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "daily_core",
                title: LocalizedText(zhCN: "今日重点", zhTW: "今日重點", en: "Today's Focus"),
                description: LocalizedText(zhCN: "今天最核心的状态和最管用的做法", zhTW: "今天最核心的狀態和最管用的做法", en: "Today's main takeaway and the most useful move"),
                normalizedX: 0.5,
                normalizedY: 0.5
            ),
        ]
    )

    // MARK: - 2. Yes / No (1 Card)
    public static let yesNoSpread = TarotSpread(
        id: .yesNo,
        cardCount: 1,
        difficulty: .beginner,
        estimatedMinutes: 1,
        systemImage: "circle.lefthalf.filled.righthalf.striped.horizontal",
        name: LocalizedText(zhCN: "是非速断", zhTW: "是非速斷", en: "Yes or No"),
        tagline: LocalizedText(zhCN: "抽 1 张牌，直接给出能成或先缓一缓的结论", zhTW: "抽 1 張牌，直接給出能成或先緩一緩的結論", en: "One card for a straight yes, no, or wait"),
        description: LocalizedText(
            zhCN: "适合问能不能、该不该、会不会这类是非题，直接给出倾向和决定成败的条件。",
            zhTW: "適合問能不能、該不該、會不會這類是非題，直接給出傾向和決定成敗的條件。",
            en: "For yes-or-no questions. Gives a lean and the condition that decides it."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "yes_no_verdict",
                title: LocalizedText(zhCN: "直接结论", zhTW: "直接結論", en: "Direct Answer"),
                description: LocalizedText(zhCN: "这件事成算大不大，关键卡在哪个条件", zhTW: "這件事成算大不大，關鍵卡在哪個條件", en: "How likely it is to work, and which condition matters most"),
                normalizedX: 0.5,
                normalizedY: 0.5
            ),
        ]
    )

    // MARK: - 3. Past, Now, Next (3 Cards)
    public static let threeTimeSpread = TarotSpread(
        id: .threeTime,
        cardCount: 3,
        difficulty: .beginner,
        estimatedMinutes: 3,
        systemImage: "timeline.selection",
        name: LocalizedText(zhCN: "来龙去脉三张牌", zhTW: "來龍去脈三張牌", en: "Past, Now, Next"),
        tagline: LocalizedText(zhCN: "抽 3 张牌，看怎么走到这一步、现在抓什么、结果会怎样", zhTW: "抽 3 張牌，看怎麼走到這一步、現在抓什麼、結果會怎樣", en: "Three cards: how it started, what matters now, where it lands"),
        description: LocalizedText(
            zhCN: "最通用的 3 张牌：按起因、现状、结果三步把一件事讲清楚。",
            zhTW: "最通用的 3 張牌：按起因、現狀、結果三步把一件事講清楚。",
            en: "The most general three-card layout: cause, current lever, and likely outcome."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "past",
                title: LocalizedText(zhCN: "事情起因", zhTW: "事情起因", en: "How It Started"),
                description: LocalizedText(zhCN: "真正造成今天局面的前因", zhTW: "真正造成今天局面的前因", en: "What actually led to the current situation"),
                normalizedX: 0.18,
                normalizedY: 0.52
            ),
            SpreadPosition(
                index: 1,
                key: "present",
                title: LocalizedText(zhCN: "眼下关键", zhTW: "眼下關鍵", en: "Key Right Now"),
                description: LocalizedText(zhCN: "现在最核心的矛盾，和你手里能动的地方", zhTW: "現在最核心的矛盾，和你手裡能動的地方", en: "The main issue now and what you can control"),
                normalizedX: 0.50,
                normalizedY: 0.44
            ),
            SpreadPosition(
                index: 2,
                key: "future",
                title: LocalizedText(zhCN: "后续结果", zhTW: "後續結果", en: "Likely Outcome"),
                description: LocalizedText(zhCN: "照目前的趋势发展下去，最后会落在哪", zhTW: "照目前的趨勢發展下去，最後會落在哪", en: "Where things land if the current trend holds"),
                normalizedX: 0.82,
                normalizedY: 0.52
            ),
        ]
    )

    // MARK: - 4. Thoughts, Action, Heart (3 Cards)
    public static let threeMindBodySpiritSpread = TarotSpread(
        id: .threeMindBodySpirit,
        cardCount: 3,
        difficulty: .beginner,
        estimatedMinutes: 3,
        systemImage: "sparkles.rectangle.stack.fill",
        name: LocalizedText(zhCN: "解内耗三张牌", zhTW: "解內耗三張牌", en: "Thoughts, Action, Heart"),
        tagline: LocalizedText(zhCN: "抽 3 张牌，分清脑子里的纠结、现实该做的事和心里真正要的", zhTW: "抽 3 張牌，分清腦子裡的糾結、現實該做的事和心裡真正要的", en: "Three cards: mental noise, real action, and what you truly want"),
        description: LocalizedText(
            zhCN: "想太多、拿不定主意时用：分清哪些是瞎焦虑，现实里第一步该做什么。",
            zhTW: "想太多、拿不定主意時用：分清哪些是瞎焦慮，現實裡第一步該做什麼。",
            en: "Use when you're overthinking. Separates noise from real action and what you want."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "mind",
                title: LocalizedText(zhCN: "脑子里的纠结", zhTW: "腦子裡的糾結", en: "Mental Knot"),
                description: LocalizedText(zhCN: "你反复想、一直放不下的念头", zhTW: "你反覆想、一直放不下的念頭", en: "What your mind keeps circling"),
                normalizedX: 0.20,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 1,
                key: "body",
                title: LocalizedText(zhCN: "现实该做的事", zhTW: "現實該做的事", en: "What To Do"),
                description: LocalizedText(zhCN: "日常里最管用的一步行动", zhTW: "日常裡最管用的一步行動", en: "The most useful practical step in daily life"),
                normalizedX: 0.50,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 2,
                key: "spirit",
                title: LocalizedText(zhCN: "心里真正要的", zhTW: "心裡真正要的", en: "What You Want"),
                description: LocalizedText(zhCN: "抛开顾虑后，你内心真正认准的答案", zhTW: "拋開顧慮後，你內心真正認準的答案", en: "The answer your heart settles on once worries are set aside"),
                normalizedX: 0.80,
                normalizedY: 0.50
            ),
        ]
    )

    // MARK: - 5. Two-Path Choice (5 Cards)
    public static let twoPathsSpread = TarotSpread(
        id: .twoPaths,
        cardCount: 5,
        difficulty: .intermediate,
        estimatedMinutes: 5,
        systemImage: "arrow.triangle.branch",
        name: LocalizedText(zhCN: "二选一对比", zhTW: "二選一對比", en: "Two-Path Choice"),
        tagline: LocalizedText(zhCN: "抽 5 张牌，把两条路摆出来比过程和结果", zhTW: "抽 5 張牌，把兩條路擺出來比過程和結果", en: "Five cards: compare both paths on process and result"),
        description: LocalizedText(
            zhCN: "纠结跳槽还是留下、主动还是放弃时用：两条路走起来累不累、结局好不好，一次比清楚。",
            zhTW: "糾結跳槽還是留下、主動還是放棄時用：兩條路走起來累不累、結局好不好，一次比清楚。",
            en: "For a real choice between two options. Compares how each path feels day to day and where it ends."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "chooser_core",
                title: LocalizedText(zhCN: "你的底线", zhTW: "你的底線", en: "Your Bottom Line"),
                description: LocalizedText(zhCN: "做这个决定时，你最不能委屈的地方", zhTW: "做這個決定時，你最不能委屈的地方", en: "What you can't give up on this decision"),
                normalizedX: 0.50,
                normalizedY: 0.80
            ),
            SpreadPosition(
                index: 1,
                key: "path_a_process",
                title: LocalizedText(zhCN: "选 A 的过程", zhTW: "選 A 的過程", en: "Option A: Day to Day"),
                description: LocalizedText(zhCN: "走方案 A 这一路，实际会是什么体验", zhTW: "走方案 A 這一路，實際會是什麼體驗", en: "What walking Option A is really like"),
                normalizedX: 0.28,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 2,
                key: "path_a_outcome",
                title: LocalizedText(zhCN: "选 A 的结果", zhTW: "選 A 的結果", en: "Option A: Result"),
                description: LocalizedText(zhCN: "走方案 A 最后大概会落到哪里", zhTW: "走方案 A 最後大概會落到哪裡", en: "Where Option A most likely ends up"),
                normalizedX: 0.18,
                normalizedY: 0.20
            ),
            SpreadPosition(
                index: 3,
                key: "path_b_process",
                title: LocalizedText(zhCN: "选 B 的过程", zhTW: "選 B 的過程", en: "Option B: Day to Day"),
                description: LocalizedText(zhCN: "走方案 B 这一路，实际会是什么体验", zhTW: "走方案 B 這一路，實際會是什麼體驗", en: "What walking Option B is really like"),
                normalizedX: 0.72,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 4,
                key: "path_b_outcome",
                title: LocalizedText(zhCN: "选 B 的结果", zhTW: "選 B 的結果", en: "Option B: Result"),
                description: LocalizedText(zhCN: "走方案 B 最后大概会落到哪里", zhTW: "走方案 B 最後大概會落到哪裡", en: "Where Option B most likely ends up"),
                normalizedX: 0.82,
                normalizedY: 0.20
            ),
        ]
    )

    // MARK: - 6. Five-Card Overview (5 Cards, general questions)
    public static let fiveGeneralSpread = TarotSpread(
        id: .fiveGeneral,
        cardCount: 5,
        difficulty: .intermediate,
        estimatedMinutes: 5,
        systemImage: "square.grid.2x2.fill",
        name: LocalizedText(zhCN: "五张综合看", zhTW: "五張綜合看", en: "Five-Card Overview"),
        tagline: LocalizedText(zhCN: "抽 5 张牌，看现状、卡点、能借的力、建议和走向", zhTW: "抽 5 張牌，看現狀、卡點、能借的力、建議和走向", en: "Five cards: where things stand, the block, what helps, advice, and direction"),
        description: LocalizedText(
            zhCN: "适合不是二选一、也不是感情的问题：从现状看起，找出卡点和能借的力，最后落到具体做法。",
            zhTW: "適合不是二選一、也不是感情的問題：從現狀看起，找出卡點和能借的力，最後落到具體做法。",
            en: "For questions that are neither a choice nor about a relationship. Starts from where things stand and ends with a concrete step."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "now_state",
                title: LocalizedText(zhCN: "现在的情况", zhTW: "現在的情況", en: "Where Things Stand"),
                description: LocalizedText(zhCN: "这件事眼下实际是什么样", zhTW: "這件事眼下實際是什麼樣", en: "What the situation looks like right now"),
                normalizedX: 0.50,
                normalizedY: 0.82
            ),
            SpreadPosition(
                index: 1,
                key: "blocker",
                title: LocalizedText(zhCN: "卡在哪里", zhTW: "卡在哪裡", en: "What's Blocking It"),
                description: LocalizedText(zhCN: "眼下最拖慢进度、最费劲的地方", zhTW: "眼下最拖慢進度、最費勁的地方", en: "The main thing slowing things down"),
                normalizedX: 0.20,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 2,
                key: "helper",
                title: LocalizedText(zhCN: "能帮上忙的", zhTW: "能幫上忙的", en: "What Can Help"),
                description: LocalizedText(zhCN: "手里或身边已经在帮你的条件和人", zhTW: "手裡或身邊已經在幫你的條件和人", en: "Resources or people already working in your favor"),
                normalizedX: 0.80,
                normalizedY: 0.50
            ),
            SpreadPosition(
                index: 3,
                key: "advice",
                title: LocalizedText(zhCN: "建议怎么做", zhTW: "建議怎麼做", en: "What To Do"),
                description: LocalizedText(zhCN: "接下来最值得做的一件具体事", zhTW: "接下來最值得做的一件具體事", en: "The most useful concrete step next"),
                normalizedX: 0.36,
                normalizedY: 0.20
            ),
            SpreadPosition(
                index: 4,
                key: "possible_path",
                title: LocalizedText(zhCN: "可能的走向", zhTW: "可能的走向", en: "Likely Direction"),
                description: LocalizedText(zhCN: "照现在的势头，大概会走到哪里", zhTW: "照現在的勢頭，大概會走到哪裡", en: "Where this seems to be heading if things continue"),
                normalizedX: 0.64,
                normalizedY: 0.20
            ),
        ]
    )

    // MARK: - 7. Relationship Mirror (5 Cards, love)
    public static let loveVenusSpread = TarotSpread(
        id: .loveVenus,
        cardCount: 5,
        difficulty: .intermediate,
        estimatedMinutes: 5,
        systemImage: "heart.circle.fill",
        name: LocalizedText(zhCN: "关系五张看", zhTW: "關係五張看", en: "Relationship Mirror"),
        tagline: LocalizedText(zhCN: "抽 5 张牌，看你的状态、TA 的想法、你们的卡点和走向", zhTW: "抽 5 張牌，看你的狀態、TA 的想法、你們的卡點和走向", en: "Five cards: your side, their side, the block, and the outlook"),
        description: LocalizedText(
            zhCN: "暧昧、恋爱、冷战或深度合作都能用：把双方真实的想法和能不能继续走下去摊开来看。",
            zhTW: "曖昧、戀愛、冷戰或深度合作都能用：把雙方真實的想法和能不能繼續走下去攤開來看。",
            en: "For crushes, partners, or close bonds. Lays out both sides' real feelings and whether it can keep going."
        ),
        positions: [
            SpreadPosition(
                index: 0,
                key: "your_heart",
                title: LocalizedText(zhCN: "你的真实状态", zhTW: "你的真實狀態", en: "Your Side"),
                description: LocalizedText(zhCN: "你在这段关系里的投入和顾虑", zhTW: "你在這段關係裡的投入和顧慮", en: "How you are showing up and what holds you back"),
                normalizedX: 0.22,
                normalizedY: 0.62
            ),
            SpreadPosition(
                index: 1,
                key: "partner_heart",
                title: LocalizedText(zhCN: "TA 的真实想法", zhTW: "TA 的真實想法", en: "Their True View"),
                description: LocalizedText(zhCN: "对方目前对你的真实态度", zhTW: "對方目前對你的真實態度", en: "How the other person really feels right now"),
                normalizedX: 0.78,
                normalizedY: 0.62
            ),
            SpreadPosition(
                index: 2,
                key: "bond_core",
                title: LocalizedText(zhCN: "你们现在的默契", zhTW: "你們現在的默契", en: "Current Chemistry"),
                description: LocalizedText(zhCN: "你们现在相处的氛围和距离", zhTW: "你們現在相處的氛圍和距離", en: "The actual dynamic between you right now"),
                normalizedX: 0.50,
                normalizedY: 0.52
            ),
            SpreadPosition(
                index: 3,
                key: "hidden_challenge",
                title: LocalizedText(zhCN: "核心卡点", zhTW: "核心卡點", en: "Main Block"),
                description: LocalizedText(zhCN: "挡在你们之间、需要先解开的疙瘩", zhTW: "擋在你們之間、需要先解開的疙瘩", en: "The unspoken issue holding things back"),
                normalizedX: 0.50,
                normalizedY: 0.82
            ),
            SpreadPosition(
                index: 4,
                key: "love_future",
                title: LocalizedText(zhCN: "关系接下来的走向", zhTW: "關係接下來的走向", en: "Where It Goes"),
                description: LocalizedText(zhCN: "这段关系接下来最可能的发展", zhTW: "這段關係接下來最可能的發展", en: "Where this relationship is realistically heading"),
                normalizedX: 0.50,
                normalizedY: 0.20
            ),
        ]
    )

    // MARK: - 8. Celtic Cross (10 Cards)
    public static let celticCrossSpread = TarotSpread(
        id: .celticCross,
        cardCount: 10,
        difficulty: .master,
        estimatedMinutes: 10,
        systemImage: "sparkles",
        name: LocalizedText(zhCN: "凯尔特十字", zhTW: "凱爾特十字", en: "Celtic Cross"),
        tagline: LocalizedText(zhCN: "抽 10 张牌，遇到大事时把现状、阻力、环境和结局一次拆开看", zhTW: "抽 10 張牌，遇到大事時把現狀、阻力、環境和結局一次拆開看", en: "Ten cards for big decisions: situation, obstacles, surroundings, and outcome"),
        description: LocalizedText(
            zhCN: "最完整的 10 张牌阵：适合换方向、重大合作或复杂的困局，把明面和暗处的因素都摆出来。",
            zhTW: "最完整的 10 張牌陣：適合換方向、重大合作或複雜的困局，把明面和暗處的因素都擺出來。",
            en: "The most complete ten-card layout for major turning points or tangled situations. Maps visible and hidden factors."
        ),
        positions: [
            SpreadPosition(
                index: 0, key: "cc_present",
                title: LocalizedText(zhCN: "1. 眼下处境", zhTW: "1. 眼下處境", en: "1. Current Situation"),
                description: LocalizedText(zhCN: "这件事现在最核心的真实情况", zhTW: "這件事現在最核心的真實情況", en: "What is actually happening right now"),
                normalizedX: 0.34, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 1, key: "cc_challenge",
                title: LocalizedText(zhCN: "2. 直接阻力", zhTW: "2. 直接阻力", en: "2. Main Obstacle"),
                description: LocalizedText(zhCN: "眼前最直接挡路的变量", zhTW: "眼前最直接擋路的變量", en: "The immediate hurdle in front of you"),
                normalizedX: 0.34, normalizedY: 0.50, isCrossed: true
            ),
            SpreadPosition(
                index: 2, key: "cc_subconscious",
                title: LocalizedText(zhCN: "3. 深层根源", zhTW: "3. 深層根源", en: "3. Hidden Root"),
                description: LocalizedText(zhCN: "表面之下真正推着事情走的原因", zhTW: "表面之下真正推著事情走的原因", en: "The deeper cause under the surface"),
                normalizedX: 0.34, normalizedY: 0.82
            ),
            SpreadPosition(
                index: 3, key: "cc_past",
                title: LocalizedText(zhCN: "4. 近期前因", zhTW: "4. 近期前因", en: "4. Recent Past"),
                description: LocalizedText(zhCN: "刚发生不久、还在起作用的背景", zhTW: "剛發生不久、還在起作用的背景", en: "Recent events still shaping things"),
                normalizedX: 0.14, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 4, key: "cc_crown",
                title: LocalizedText(zhCN: "5. 你期待的目标", zhTW: "5. 你期待的目標", en: "5. Desired Goal"),
                description: LocalizedText(zhCN: "你最想拿到的理想结果", zhTW: "你最想拿到的理想結果", en: "The best outcome you are aiming for"),
                normalizedX: 0.34, normalizedY: 0.18
            ),
            SpreadPosition(
                index: 5, key: "cc_near_future",
                title: LocalizedText(zhCN: "6. 下一步变化", zhTW: "6. 下一步變化", en: "6. Next Shift"),
                description: LocalizedText(zhCN: "很快就会迎面而来的新动向", zhTW: "很快就會迎面而來的新動向", en: "What is about to happen next"),
                normalizedX: 0.54, normalizedY: 0.50
            ),
            SpreadPosition(
                index: 6, key: "cc_self",
                title: LocalizedText(zhCN: "7. 你的应对姿态", zhTW: "7. 你的應對姿態", en: "7. Your Stance"),
                description: LocalizedText(zhCN: "你现在的心态，和手里能用的筹码", zhTW: "你現在的心態，和手裡能用的籌碼", en: "How you are handling it and what you have to work with"),
                normalizedX: 0.82, normalizedY: 0.86
            ),
            SpreadPosition(
                index: 7, key: "cc_environment",
                title: LocalizedText(zhCN: "8. 周围的人和环境", zhTW: "8. 周圍的人和環境", en: "8. Outside Forces"),
                description: LocalizedText(zhCN: "身边人的态度和客观条件", zhTW: "身邊人的態度和客觀條件", en: "Other people's attitudes and outside conditions"),
                normalizedX: 0.82, normalizedY: 0.62
            ),
            SpreadPosition(
                index: 8, key: "cc_hopes_fears",
                title: LocalizedText(zhCN: "9. 期待与顾虑", zhTW: "9. 期待與顧慮", en: "9. Hopes and Worries"),
                description: LocalizedText(zhCN: "你既盼望又怕落空的地方", zhTW: "你既盼望又怕落空的地方", en: "What you hope for and quietly worry about"),
                normalizedX: 0.82, normalizedY: 0.38
            ),
            SpreadPosition(
                index: 9, key: "cc_outcome",
                title: LocalizedText(zhCN: "10. 最终结局", zhTW: "10. 最終結局", en: "10. Final Outcome"),
                description: LocalizedText(zhCN: "所有因素合在一起后最可能的结果", zhTW: "所有因素合在一起後最可能的結果", en: "Where everything lands if current trends hold"),
                normalizedX: 0.82, normalizedY: 0.14
            ),
        ],
        reservedMinimumTier: .starlightPlus
    )
}
