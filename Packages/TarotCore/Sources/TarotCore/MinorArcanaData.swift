import Foundation
import TarotKit

enum MinorArcanaData {
    private struct MinorSeed {
        let suit: TarotSuit
        let number: Int // 1 (Ace) ... 10, 11 (Page), 12 (Knight), 13 (Queen), 14 (King)
        let polarity: YesNoPolarity
        let upKW: ([String], [String], [String])
        let revKW: ([String], [String], [String])
        let upCore: (String, String, String)
        let revCore: (String, String, String)
        let upAdvice: (String, String, String)
        let revAdvice: (String, String, String)
    }

    static func buildAll() -> [TarotCard] {
        allSeeds.enumerated().map { offset, s in
            let cardIndex = 22 + offset
            let id = String(format: "%@-%02d", s.suit.rawValue, s.number)
            let roman = rankRoman(s.number)
            let cardName = buildCardName(suit: s.suit, number: s.number)
            let astro = suitAstrology(suit: s.suit, number: s.number)
            let motif = suitMotif(suit: s.suit, number: s.number)
            let element = s.suit.defaultElement

            // Suit-level love/career/wealth lines follow the card's actual tone: an upright "no" card
            // (e.g. Three of Swords) gets the cautionary line, its reversal the hopeful one.
            let upDomains = expandDomains(
                suit: s.suit,
                isUpright: s.polarity != .no,
                core: s.upCore,
                advice: s.upAdvice
            )
            let revDomains = expandDomains(
                suit: s.suit,
                isUpright: s.polarity == .no,
                core: s.revCore,
                advice: s.revAdvice
            )

            return TarotCard(
                id: id,
                index: cardIndex,
                arcana: .minor,
                suit: s.suit,
                number: s.number,
                roman: roman,
                element: element,
                astrology: astro,
                yesNoPolarity: s.polarity,
                motif: motif,
                name: cardName,
                uprightKeywords: LocalizedList(zhCN: s.upKW.0, zhTW: s.upKW.1, en: s.upKW.2),
                reversedKeywords: LocalizedList(zhCN: s.revKW.0, zhTW: s.revKW.1, en: s.revKW.2),
                uprightMeaning: upDomains,
                reversedMeaning: revDomains,
                affirmation: buildAffirmation(suit: s.suit)
            )
        }
    }

    private static func rankRoman(_ n: Int) -> String {
        switch n {
        case 1: return "A"
        case 2: return "II"
        case 3: return "III"
        case 4: return "IV"
        case 5: return "V"
        case 6: return "VI"
        case 7: return "VII"
        case 8: return "VIII"
        case 9: return "IX"
        case 10: return "X"
        case 11: return "P"
        case 12: return "Kn"
        case 13: return "Q"
        default: return "K"
        }
    }

    private static func buildCardName(suit: TarotSuit, number: Int) -> LocalizedText {
        let suitCN = suit.localizedName.zhCN
        let suitTW = suit.localizedName.zhTW
        let suitEN = suit.localizedName.en

        let rankCN: String
        let rankTW: String
        let rankEN: String

        switch number {
        case 1: (rankCN, rankTW, rankEN) = ("首牌", "王牌", "Ace")
        case 2: (rankCN, rankTW, rankEN) = ("二", "二", "Two")
        case 3: (rankCN, rankTW, rankEN) = ("三", "三", "Three")
        case 4: (rankCN, rankTW, rankEN) = ("四", "四", "Four")
        case 5: (rankCN, rankTW, rankEN) = ("五", "五", "Five")
        case 6: (rankCN, rankTW, rankEN) = ("六", "六", "Six")
        case 7: (rankCN, rankTW, rankEN) = ("七", "七", "Seven")
        case 8: (rankCN, rankTW, rankEN) = ("八", "八", "Eight")
        case 9: (rankCN, rankTW, rankEN) = ("九", "九", "Nine")
        case 10: (rankCN, rankTW, rankEN) = ("十", "十", "Ten")
        case 11: (rankCN, rankTW, rankEN) = ("侍从", "侍者", "Page")
        case 12: (rankCN, rankTW, rankEN) = ("骑士", "騎士", "Knight")
        case 13: (rankCN, rankTW, rankEN) = ("王后", "皇后", "Queen")
        default: (rankCN, rankTW, rankEN) = ("国王", "國王", "King")
        }

        return LocalizedText(
            zhCN: "\(suitCN)\(rankCN)",
            zhTW: "\(suitTW)\(rankTW)",
            en: "\(rankEN) of \(suitEN)"
        )
    }

    private static func suitAstrology(suit: TarotSuit, number: Int) -> LocalizedText {
        switch (suit, number) {
        case (.wands, _):
            return LocalizedText(zhCN: "火之灵 · 创造与行动", zhTW: "火之靈 · 創造與行動", en: "Fire · Passion & Action")
        case (.cups, _):
            return LocalizedText(zhCN: "水之灵 · 情感与直觉", zhTW: "水之靈 · 情感與直覺", en: "Water · Emotion & Intuition")
        case (.swords, _):
            return LocalizedText(zhCN: "风之灵 · 思维与真相", zhTW: "風之靈 · 思維與真相", en: "Air · Intellect & Truth")
        default:
            return LocalizedText(zhCN: "土之灵 · 丰盛与根基", zhTW: "土之靈 · 豐盛與根基", en: "Earth · Craft & Abundance")
        }
    }

    private static func suitMotif(suit: TarotSuit, number: Int) -> SacredMotif {
        if number >= 13 { return .crownChariot }
        switch suit {
        case .wands: return .flamingWand
        case .cups: return .sacredChalice
        case .swords: return .crossedBlades
        default: return .astralPentacle
        }
    }

    private static func buildAffirmation(suit: TarotSuit) -> LocalizedText {
        switch suit {
        case .wands:
            return LocalizedText(
                zhCN: "我愿意主动开始，用行动把想法变成现实。",
                zhTW: "我願意主動開始，用行動把想法變成現實。",
                en: "I'm willing to start, and I'll turn my ideas into action."
            )
        case .cups:
            return LocalizedText(
                zhCN: "我愿意坦诚地面对自己的感受，也体贴身边的人。",
                zhTW: "我願意坦誠地面對自己的感受，也體貼身邊的人。",
                en: "I'm willing to be honest about my feelings and considerate of the people around me."
            )
        case .swords:
            return LocalizedText(
                zhCN: "我会先把事情想清楚，再说出口，也再做决定。",
                zhTW: "我會先把事情想清楚，再說出口，也再做決定。",
                en: "I think things through before I speak or decide."
            )
        default:
            return LocalizedText(
                zhCN: "我愿意踏实地做事，一步一步把生活经营好。",
                zhTW: "我願意踏實地做事，一步一步把生活經營好。",
                en: "I'm willing to work steadily and build my life one step at a time."
            )
        }
    }

    private static func expandDomains(
        suit: TarotSuit,
        isUpright: Bool,
        core: (String, String, String),
        advice: (String, String, String)
    ) -> CardDimensionMeaning {
        let love: LocalizedText
        let career: LocalizedText
        let wealth: LocalizedText

        switch (suit, isUpright) {
        case (.wands, true):
            love = LocalizedText(
                zhCN: "感情上你比较主动，会直接说出心意，对方也容易被你的热情带动。",
                zhTW: "感情上你比較主動，會直接說出心意，對方也容易被你的熱情帶動。",
                en: "In love, you take initiative and speak your mind. Your enthusiasm is easy for others to feel."
            )
            career = LocalizedText(
                zhCN: "工作上你的行动力强，适合主动接任务、推进关键目标，并让人看到成果。",
                zhTW: "工作上你的行動力強，適合主動接任務、推進關鍵目標，並讓人看到成果。",
                en: "At work, your drive is high. Take on tasks, push key goals, and let people see results."
            )
            wealth = LocalizedText(
                zhCN: "可以主动找新的收入来源或副业，你的行动会带来实际的回报。",
                zhTW: "可以主動找新的收入來源或副業，你的行動會帶來實際的回報。",
                en: "Look for new income or a side job. Your action can bring real returns."
            )
        case (.wands, false):
            love = LocalizedText(
                zhCN: "感情里别太急躁，多听对方说，给彼此一点空间。",
                zhTW: "感情裡別太急躁，多聽對方說，給彼此一點空間。",
                en: "Don't rush things in love. Listen more and give each other room."
            )
            career = LocalizedText(
                zhCN: "精力可能分散或太满，先排好优先顺序，只做最重要的事。",
                zhTW: "精力可能分散或太滿，先排好優先順序，只做最重要的事。",
                en: "Your energy may be scattered or overfilled. Set priorities and focus on the most important work."
            )
            wealth = LocalizedText(
                zhCN: "先别冲动投入，确认回报和时间表再决定。",
                zhTW: "先別衝動投入，確認回報和時間表再決定。",
                en: "Don't invest on impulse. Confirm the returns and timeline first."
            )
        case (.cups, true):
            love = LocalizedText(
                zhCN: "感情上你会先说出感受，也会照顾对方的心情，关系会比较温暖。",
                zhTW: "感情上你會先說出感受，也會照顧對方的心情，關係會比較溫暖。",
                en: "In love, you open up first and look after the other person's feelings. The bond feels warm."
            )
            career = LocalizedText(
                zhCN: "工作上你擅长理解别人、建立信任，团队合作的时候比较顺。",
                zhTW: "工作上你擅長理解別人、建立信任，團隊合作的時候比較順。",
                en: "At work, you're good at understanding people and building trust. Teamwork goes smoothly."
            )
            wealth = LocalizedText(
                zhCN: "理财上要分清楚哪些是真的需要，哪些只是为了心情好。",
                zhTW: "理財上要分清楚哪些是真的需要，哪些只是為了心情好。",
                en: "With money, separate what you really need from what just makes you feel good for a moment."
            )
        case (.cups, false):
            love = LocalizedText(
                zhCN: "感情上别想太多，也别猜测对方的心意，直接问清楚比较好。",
                zhTW: "感情上別想太多，也別猜測對方的心意，直接問清楚比較好。",
                en: "In love, don't overthink or guess what the other person feels. Ask directly."
            )
            career = LocalizedText(
                zhCN: "工作上容易受情绪影响，先把情绪放一边，用事实来判断。",
                zhTW: "工作上容易受情緒影響，先把情緒放一邊，用事實來判斷。",
                en: "At work, your mood may be influencing you. Set the feelings aside and judge by facts."
            )
            wealth = LocalizedText(
                zhCN: "花钱时别只想安慰自己，先看看真正需要什么。",
                zhTW: "花錢時別只想安慰自己，先看看真正需要什麼。",
                en: "When spending, don't just buy for comfort. Check what you actually need."
            )
        case (.swords, true):
            love = LocalizedText(
                zhCN: "感情里你说话直接，能把问题讲清楚。说话时多用温和的语气，对方更容易接受。",
                zhTW: "感情裡你說話直接，能把問題講清楚。說話時多用溫和的語氣，對方更容易接受。",
                en: "In love, you speak plainly and can explain problems clearly. A gentler tone helps the other person hear you."
            )
            career = LocalizedText(
                zhCN: "工作上适合分析问题、做判断、规划方案。把关键的风险先列出来。",
                zhTW: "工作上適合分析問題、做判斷、規劃方案。把關鍵的風險先列出來。",
                en: "At work, you're good at analysis, judgment, and planning. List the key risks first."
            )
            wealth = LocalizedText(
                zhCN: "理财时用数据和条款说话，把合约和费用看清楚再决定。",
                zhTW: "理財時用數據和條款說話，把合約和費用看清楚再決定。",
                en: "With money, rely on data and terms. Read the contract and fees before you decide."
            )
        case (.swords, false):
            love = LocalizedText(
                zhCN: "感情里别急着下结论，也别把话说得太狠。先冷静，再谈。",
                zhTW: "感情裡別急著下結論，也別把話說得太狠。先冷靜，再談。",
                en: "In love, don't jump to conclusions or speak too harshly. Cool off, then talk."
            )
            career = LocalizedText(
                zhCN: "工作上别一直钻牛角尖，换个人讨论一下，或写下来一步步验证。",
                zhTW: "工作上別一直鑽牛角尖，換個人討論一下，或寫下來一步步驗證。",
                en: "At work, don't get stuck in your head. Talk it over with someone or test one step at a time."
            )
            wealth = LocalizedText(
                zhCN: "焦虑或太累的时候先别做财务决定，等头脑清楚了再看。",
                zhTW: "焦慮或太累的時候先別做財務決定，等頭腦清楚了再看。",
                en: "When you're anxious or exhausted, hold off on money decisions until your head is clear."
            )
        case (_, true):
            love = LocalizedText(
                zhCN: "感情上你重视实际的付出，会用具体的行动表达在乎，对方会感到安心。",
                zhTW: "感情上你重視實際的付出，會用具體的行動表達在乎，對方會感到安心。",
                en: "In love, you show care through concrete actions, and the other person can feel secure."
            )
            career = LocalizedText(
                zhCN: "工作上你做事扎实，能把任务完整地交出去，也容易得到信任。",
                zhTW: "工作上你做事紮實，能把任務完整地交出去，也容易得到信任。",
                en: "At work, you're solid and dependable. You finish tasks properly and earn trust."
            )
            wealth = LocalizedText(
                zhCN: "理财可以从稳定的收入和储蓄开始。长期做下去，财务会越来越稳。",
                zhTW: "理財可以從穩定的收入和儲蓄開始。長期做下去，財務會越來越穩。",
                en: "Start with steady income and savings. Keep doing it, and your finances get stronger."
            )
        default:
            love = LocalizedText(
                zhCN: "感情里别只顾着眼前的现实问题，也留一点时间给彼此。",
                zhTW: "感情裡別只顧著眼前的現實問題，也留一點時間給彼此。",
                en: "In love, don't focus only on practical problems. Make time for each other too."
            )
            career = LocalizedText(
                zhCN: "工作上别只盯着进度，也要检查质量，并留意自己的状态。",
                zhTW: "工作上別只盯著進度，也要檢查品質，並留意自己的狀態。",
                en: "At work, don't watch only the schedule. Check quality too, and notice your own state."
            )
            wealth = LocalizedText(
                zhCN: "理财上先检查开支和收入，别让小的漏洞慢慢变大。",
                zhTW: "理財上先檢查開支和收入，別讓小的漏洞慢慢變大。",
                en: "With money, check spending and income first so small leaks don't grow."
            )
        }

        // Lead with the card's own meaning so the area line never drifts away from the card.
        func withCore(_ area: LocalizedText) -> LocalizedText {
            LocalizedText(zhCN: "\(core.0)\(area.zhCN)", zhTW: "\(core.1)\(area.zhTW)", en: "\(core.2) \(area.en)")
        }
        return CardDimensionMeaning(
            summary: LocalizedText(zhCN: core.0, zhTW: core.1, en: core.2),
            love: withCore(love),
            career: withCore(career),
            wealth: withCore(wealth),
            advice: LocalizedText(zhCN: advice.0, zhTW: advice.1, en: advice.2)
        )
    }

    private static let allSeeds: [MinorSeed] = wandsSeeds + cupsSeeds + swordsSeeds + pentaclesSeeds

    // MARK: - 14 Wands (Fire)
    private static let wandsSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .wands, number: 1, polarity: .yes,
            upKW: (["灵感火花", "新的行动", "热情冒出"], ["靈感火花", "新的行動", "熱情冒出"], ["Creative Spark", "Bold Start", "Enthusiasm"]),
            revKW: (["起步犹豫", "动力不足", "想法未成熟"], ["起步猶豫", "動力不足", "想法未成熟"], ["Hesitation", "Low Drive", "Idea Not Ready"]),
            upCore: ("新想法冒出来了，你有想动手的冲劲。", "新想法冒出來了，你有想動手的衝勁。", "A new idea has sparked, and you feel ready to act."),
            revCore: ("心里有想法，但还没找到开始的切入点。先理清楚第一步要做什么。", "心裡有想法，但還沒找到開始的切入點。先理清楚第一步要做什麼。", "You have an idea, but no clear starting point yet. Work out the first step."),
            upAdvice: ("趁热情还在，马上动手做第一步。", "趁熱情還在，馬上動手做第一步。", "Start the first step while your enthusiasm is high."),
            revAdvice: ("先把想法写清楚，再开始做。", "先把想法寫清楚，再開始做。", "Write the idea down clearly before you begin.")
        ),
        MinorSeed(
            suit: .wands, number: 2, polarity: .yes,
            upKW: (["长远规划", "看得更远", "统筹安排"], ["長遠規劃", "看得更遠", "統籌安排"], ["Long-Term Plan", "Bigger View", "Planning"]),
            revKW: (["不敢走出去", "计划拖延", "怕未知"], ["不敢走出去", "計畫拖延", "怕未知"], ["Playing It Safe", "Delayed Plan", "Fear of the Unknown"]),
            upCore: ("你开始规划更大的目标，想走出现在的舒适圈。", "你開始規劃更大的目標，想走出現在的舒適圈。", "You're planning a bigger goal and want to step beyond your comfort zone."),
            revCore: ("你还在舒适圈和新目标之间犹豫，缺一个具体的计划。", "你還在舒適圈和新目標之間猶豫，缺一個具體的計畫。", "You're torn between your comfort zone and a new goal, and you lack a concrete plan."),
            upAdvice: ("把大目标拆成一份可以执行的计划。", "把大目標拆成一份可以執行的計畫。", "Break the big goal into a plan you can actually carry out."),
            revAdvice: ("先试一件小事，降低尝试新东西的风险。", "先試一件小事，降低嘗試新東西的風險。", "Try one small thing first to lower the risk.")
        ),
        MinorSeed(
            suit: .wands, number: 3, polarity: .yes,
            upKW: (["向外拓展", "机会在前", "等待回音"], ["向外拓展", "機會在前", "等待回音"], ["Expansion", "Opportunity Ahead", "Waiting for Results"]),
            revKW: (["进展慢", "等待太久", "沟通不畅"], ["進展慢", "等待太久", "溝通不暢"], ["Slow Progress", "Long Wait", "Poor Coordination"]),
            upCore: ("你之前的付出开始有回应，合作或新机会可能会出现。", "你之前的付出開始有回應，合作或新機會可能會出現。", "Your earlier efforts are starting to get responses. New partnerships or chances may appear."),
            revCore: ("结果比预期慢一点，可能是某个环节还没接上。", "結果比預期慢一點，可能是某個環節還沒接上。", "Results are slower than expected. A step in the process may not be connected yet."),
            upAdvice: ("主动联络合作的人，扩大你的圈子。", "主動聯絡合作的人，擴大你的圈子。", "Reach out to potential partners and widen your circle."),
            revAdvice: ("检查一下哪里卡住了，再耐心等。", "檢查一下哪裡卡住了，再耐心等。", "Check where things are stuck, then wait patiently.")
        ),
        MinorSeed(
            suit: .wands, number: 4, polarity: .yes,
            upKW: (["阶段庆祝", "安稳落脚", "团聚"], ["階段慶祝", "安穩落腳", "團聚"], ["Celebration", "Settling In", "Reunion"]),
            revKW: (["庆祝不足", "生活变动", "关系起伏"], ["慶祝不足", "生活變動", "關係起伏"], ["Missed Celebration", "Change", "Family Tension"]),
            upCore: ("你完成了一个阶段，生活变得稳定，值得好好庆祝。", "你完成了一個階段，生活變得穩定，值得好好慶祝。", "You've finished a stage and life feels stable. It's worth celebrating."),
            revCore: ("你太忙，没有停下来庆祝已经做到的事。生活也可能正在过渡期。", "你太忙，沒有停下來慶祝已經做到的事。生活也可能正在過渡期。", "You've been too busy to celebrate what you've done. Life may also be in a transition."),
            upAdvice: ("和重要的人一起庆祝这个阶段的成果。", "和重要的人一起慶祝這個階段的成果。", "Celebrate this milestone with the people who matter."),
            revAdvice: ("给自己找个小小的庆祝理由，好好休息。", "給自己找個小小的慶祝理由，好好休息。", "Find a small reason to celebrate and give yourself a break.")
        ),
        MinorSeed(
            suit: .wands, number: 5, polarity: .no,
            upKW: (["竞争", "观点相左", "互相切磋"], ["競爭", "觀點相左", "互相切磋"], ["Competition", "Clashing Views", "Debate"]),
            revKW: (["避开争执", "化解冲突", "停止内耗"], ["避開爭執", "化解衝突", "停止內耗"], ["Avoiding Conflict", "Settling Down", "Ending Infighting"]),
            upCore: ("几方意见不同，争论比较多，但这种摩擦也能逼出更好的想法。", "幾方意見不同，爭論比較多，但這種摩擦也能逼出更好的想法。", "People disagree and debate heats up, but this friction can produce better ideas."),
            revCore: ("争执正在平息，或者你决定不再陪着吵。", "爭執正在平息，或者你決定不再陪著吵。", "The argument is cooling down, or you've decided not to keep fighting."),
            upAdvice: ("把意见不同当成讨论的机会，理清双方的重点。", "把意見不同當成討論的機會，理清雙方的重點。", "Treat disagreement as a chance to talk things through and find common ground."),
            revAdvice: ("不必每次争论都参与，把力气留给重要的事。", "不必每次爭論都參與，把力氣留給重要的事。", "You don't need to join every argument. Save your energy for what matters.")
        ),
        MinorSeed(
            suit: .wands, number: 6, polarity: .yes,
            upKW: (["获得认可", "得到肯定", "自信"], ["獲得認可", "得到肯定", "自信"], ["Recognition", "Praise", "Confidence"]),
            revKW: (["低调", "太在意别人的看法", "骄傲过头"], ["低調", "太在意別人的看法", "驕傲過頭"], ["Quiet Success", "Seeking Approval", "Too Much Pride"]),
            upCore: ("你的努力被看见了，别人开始肯定你的成绩。", "你的努力被看見了，別人開始肯定你的成績。", "Your effort is being noticed, and people are recognizing your results."),
            revCore: ("你太在意外界的评价，成绩其实不必靠别人说才算数。", "你太在意外界的評價，成績其實不必靠別人說才算數。", "You're worrying too much about others' opinions. Your results count even without their praise."),
            upAdvice: ("大方接受肯定，也感谢帮助过你的人。", "大方接受肯定，也感謝幫助過你的人。", "Accept the praise graciously and thank the people who helped."),
            revAdvice: ("给自己一点肯定，不必一直等别人鼓掌。", "給自己一點肯定，不必一直等別人鼓掌。", "Give yourself credit. You don't have to wait for applause.")
        ),
        MinorSeed(
            suit: .wands, number: 7, polarity: .yes,
            upKW: (["坚持立场", "守住优势", "据理力争"], ["堅持立場", "守住優勢", "據理力爭"], ["Standing Firm", "Holding Ground", "Defending Your View"]),
            revKW: (["疲于应付", "防备过度", "适时让步"], ["疲於應付", "防備過度", "適時讓步"], ["Worn Out", "Too Defensive", "Knowing When to Yield"]),
            upCore: ("你站在有利的位置，对方不断挑战，但你的立场是有道理的。", "你站在有利的位置，對方不斷挑戰，但你的立場是有道理的。", "You're in a good position and face pushback. Your position is sound, so hold it."),
            revCore: ("要应付的事情太多，你开始累了。分清哪些值得坚持，哪些可以放手。", "要應付的事情太多，你開始累了。分清哪些值得堅持，哪些可以放手。", "You're juggling too many battles and getting tired. Decide which ones are worth fighting."),
            upAdvice: ("相信自己的专业，坚守重要的原则。", "相信自己的專業，堅守重要的原則。", "Trust your expertise and stick to what matters."),
            revAdvice: ("挑选值得争的事，省下力气。", "挑選值得爭的事，省下力氣。", "Pick your battles and save your strength.")
        ),
        MinorSeed(
            suit: .wands, number: 8, polarity: .yes,
            upKW: (["快速推进", "消息快来", "进展顺利"], ["快速推進", "消息快來", "進展順利"], ["Fast Progress", "Quick News", "Smooth Going"]),
            revKW: (["进度变慢", "太急乱了", "消息延误"], ["進度變慢", "太急亂了", "消息延誤"], ["Slowdown", "Rushed Mess", "Delayed News"]),
            upCore: ("事情进展很快，好消息、行程或新进展都可能很快到来。", "事情進展很快，好消息、行程或新進展都可能很快到來。", "Things are moving fast. News, travel, or progress may arrive soon."),
            revCore: ("急着求快容易出错，消息或沟通可能有延误，先确认再行动。", "急著求快容易出錯，消息或溝通可能有延誤，先確認再行動。", "Rushing can cause mistakes. Messages may be delayed, so confirm before you act."),
            upAdvice: ("抓住这股顺风，果断做决定。", "抓住這股順風，果斷做決定。", "Use the momentum and make your decision."),
            revAdvice: ("慢下来，把细节核对清楚再发出去。", "慢下來，把細節核對清楚再發出去。", "Slow down and check the details before you send or commit.")
        ),
        MinorSeed(
            suit: .wands, number: 9, polarity: .neutral,
            upKW: (["坚持到底", "快到终点", "不轻易放弃"], ["堅持到底", "快到終點", "不輕易放棄"], ["Persistence", "Almost There", "Holding On"]),
            revKW: (["太累", "过度防备", "需要休息"], ["太累", "過度防備", "需要休息"], ["Exhaustion", "Over-Guarding", "Needing Rest"]),
            upCore: ("你受过不少挫折，还有些累，但离目标已经很近了。", "你受過不少挫折，還有些累，但離目標已經很近了。", "You've taken some hits and feel tired, but you're close to the goal."),
            revCore: ("你一直绷着神经，防备太多，身体和心都需要休息。", "你一直繃著神經，防備太多，身體和心都需要休息。", "You've been on guard for too long. Your body and mind need rest."),
            upAdvice: ("再坚持最后这一段，你做得到。", "再堅持最後這一段，你做得到。", "Hold on for the last stretch. You can do it."),
            revAdvice: ("找人分担一下，好好睡一觉。", "找人分擔一下，好好睡一覺。", "Share the load and get a proper night's sleep.")
        ),
        MinorSeed(
            suit: .wands, number: 10, polarity: .no,
            upKW: (["负担太重", "责任太多", "什么都自己扛"], ["負擔太重", "責任太多", "什麼都自己扛"], ["Heavy Load", "Too Much Duty", "Doing It All"]),
            revKW: (["学会分担", "交给别人", "放下负担"], ["學會分擔", "交給別人", "放下負擔"], ["Delegating", "Sharing the Load", "Letting Go"]),
            upCore: ("你扛了太多事，责任感很强，但已经快撑不住了。", "你扛了太多事，責任感很強，但已經快撐不住了。", "You've taken on too much. Your sense of duty is strong, but you're close to your limit."),
            revCore: ("你开始把不属于自己的事放下，学会授权，轻松了很多。", "你開始把不屬於自己的事放下，學會授權，輕鬆了很多。", "You're setting down work that isn't yours and learning to delegate. It feels lighter."),
            upAdvice: ("列一份清单，把不重要的事交给别人做。", "列一份清單，把不重要的事交給別人做。", "Make a list and hand off what isn't essential."),
            revAdvice: ("继续减负，只留下真正属于你的事。", "繼續減負，只留下真正屬於你的事。", "Keep trimming until your workload feels sustainable.")
        ),
        MinorSeed(
            suit: .wands, number: 11, polarity: .yes,
            upKW: (["好奇探索", "振奋消息", "热情初现"], ["好奇探索", "振奮消息", "熱情初現"], ["Playful Discovery", "Good News", "Fresh Passion"]),
            revKW: (["三分钟热度", "方向游移", "急于表现"], ["三分鐘熱度", "方向游移", "急於表現"], ["Fickle Spark", "Half-Baked Idea", "Restlessness"]),
            upCore: ("新点子、新爱好或远方的好消息，正唤起你的好奇心。", "新點子、新愛好或遠方的好消息，正喚起你的好奇心。", "Eager curiosity and upbeat news spark a new learning curve."),
            revCore: ("点子很多，但容易三分钟热度。选一个最想做的，认真做下去。", "點子很多，但容易三分鐘熱度。選一個最想做的，認真做下去。", "You have lots of ideas but lose interest quickly. Pick the one you care about most and stick with it."),
            upAdvice: ("带着好奇心去试，别怕显得不熟练。", "帶著好奇心去試，別怕顯得不熟練。", "Try new things with curiosity. Don't worry about looking like a beginner."),
            revAdvice: ("给新的兴趣多一点时间，先别轻易放弃。", "給新的興趣多一點時間，先別輕易放棄。", "Give a new interest more time before you drop it.")
        ),
        MinorSeed(
            suit: .wands, number: 12, polarity: .yes,
            upKW: (["勇敢行动", "冲劲", "果断"], ["勇敢行動", "衝勁", "果斷"], ["Bold Action", "Drive", "Decisive"]),
            revKW: (["冲动", "半途改变", "脾气急"], ["衝動", "半途改變", "脾氣急"], ["Impulsive", "Changing Course Midway", "Short Temper"]),
            upCore: ("你动作很快，冲劲十足，适合主动去追目标。", "你動作很快，衝勁十足，適合主動去追目標。", "You move fast and have a lot of drive. Good for chasing a goal."),
            revCore: ("冲得太快容易忽略细节，或是做到一半就换方向。", "衝得太快容易忽略細節，或是做到一半就換方向。", "Moving too fast can make you miss details or switch direction halfway."),
            upAdvice: ("行动起来，但也留意一下前面的路。", "行動起來，但也留意一下前面的路。", "Take action, but keep an eye on what's ahead."),
            revAdvice: ("行动前先停三秒，想一想风险。", "行動前先停三秒，想一想風險。", "Pause for three seconds before acting and think about the risk.")
        ),
        MinorSeed(
            suit: .wands, number: 13, polarity: .yes,
            upKW: (["自信", "温暖", "有魅力"], ["自信", "溫暖", "有魅力"], ["Confidence", "Warmth", "Charm"]),
            revKW: (["没自信", "爱比较", "脾气急"], ["沒自信", "愛比較", "脾氣急"], ["Low Confidence", "Comparing", "Temper"]),
            upCore: ("你自信又有温度，身边的人会被你吸引，也愿意跟随你。", "你自信又有溫度，身邊的人會被你吸引，也願意跟隨你。", "You are confident and warm. People are drawn to you and want to follow you."),
            revCore: ("你太在意和别人比较，影响了自己的状态。回到自己的节奏就好。", "你太在意和別人比較，影響了自己的狀態。回到自己的節奏就好。", "Comparing yourself to others has thrown you off. Return to your own pace."),
            upAdvice: ("大方展现你的才华，不用藏着。", "大方展現你的才華，不用藏著。", "Show your talents openly. You don't need to hide them."),
            revAdvice: ("停止和别人比较，重新看见自己的优点。", "停止和別人比較，重新看見自己的優點。", "Stop comparing and notice your own strengths again.")
        ),
        MinorSeed(
            suit: .wands, number: 14, polarity: .yes,
            upKW: (["有远见", "有领导力", "敢拍板"], ["有遠見", "有領導力", "敢拍板"], ["Vision", "Leadership", "Bold Decisions"]),
            revKW: (["专断", "太急", "要求太高"], ["專斷", "太急", "要求太高"], ["Domineering", "Impatient", "Too Demanding"]),
            upCore: ("你有大方向，能带领别人一起往前走。", "你有大方向，能帶領別人一起往前走。", "You have a clear big picture and can lead others forward."),
            revCore: ("标准定得太高，或者太急着推动，身边的人会有压力。多听听大家的意见。", "標準定得太高，或者太急著推動，身邊的人會有壓力。多聽聽大家的意見。", "Setting the bar too high or pushing too hard puts pressure on others. Listen to them more."),
            upAdvice: ("定好方向，带着大家一起做。", "定好方向，帶著大家一起做。", "Set the direction and bring others along with you."),
            revAdvice: ("多听一线的人怎么说，让大方向落到实处。", "多聽一線的人怎麼說，讓大方向落到實處。", "Listen to the people doing the work so your plans stay grounded.")
        ),
    ]

    // MARK: - 14 Cups (Water)
    private static let cupsSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .cups, number: 1, polarity: .yes,
            upKW: (["爱意涌现", "情感新开始", "善意"], ["愛意湧現", "情感新開始", "善意"], ["New Feelings", "Open Heart", "Kindness"]),
            revKW: (["压抑感受", "不肯敞开", "自我亏欠"], ["壓抑感受", "不肯敞開", "自我虧欠"], ["Suppressed Feelings", "Closed Off", "Guilt"]),
            upCore: ("心里有新的感动和温暖，适合敞开心情，接受身边的善意。", "心裡有新的感動和溫暖，適合敞開心情，接受身邊的善意。", "New feelings and warmth are rising. It's a good time to open up and accept kindness."),
            revCore: ("你可能压着自己的感受，或者太久没照顾自己的情绪了。", "你可能壓著自己的感受，或者太久沒照顧自己的情緒了。", "You may be holding your feelings in, or neglecting your own emotional needs."),
            upAdvice: ("说出真实的感受，接受别人的好意。", "說出真實的感受，接受別人的好意。", "Say how you really feel and accept kindness from others."),
            revAdvice: ("先照顾好自己的情绪，再去关心别人。", "先照顧好自己的情緒，再去關心別人。", "Look after your own feelings first, then care for others.")
        ),
        MinorSeed(
            suit: .cups, number: 2, polarity: .yes,
            upKW: (["双向付出", "心意相通", "默契"], ["雙向付出", "心意相通", "默契"], ["Mutual Care", "Connection", "Teamwork"]),
            revKW: (["沟通不畅", "付出不均", "暂时疏远"], ["溝通不暢", "付出不均", "暫時疏遠"], ["Poor Communication", "Uneven Effort", "Distance"]),
            upCore: ("两个人彼此看重，心意相通，感情或合作都很有默契。", "兩個人彼此看重，心意相通，感情或合作都很有默契。", "You value each other and understand each other well, in love or in work."),
            revCore: ("彼此节奏不同步，有点误会或疏远。坦白说出自己的期待，就能好一些。", "彼此節奏不同步，有點誤會或疏遠。坦白說出自己的期待，就能好一些。", "You're out of sync and a little distant. Saying what you want honestly will help."),
            upAdvice: ("主动表达感谢，也愿意多付出一点。", "主動表達感謝，也願意多付出一點。", "Say thank you and be willing to give a little more."),
            revAdvice: ("先平静下来，再用温和的语气说出你的想法。", "先平靜下來，再用溫和的語氣說出你的想法。", "Calm down first, then share your thoughts gently.")
        ),
        MinorSeed(
            suit: .cups, number: 3, polarity: .yes,
            upKW: (["朋友聚会", "开心庆祝", "团体支持"], ["朋友聚會", "開心慶祝", "團體支持"], ["Friends", "Celebration", "Community"]),
            revKW: (["社交累", "闲话多", "想一个人待着"], ["社交累", "閒話多", "想一個人待著"], ["Social Fatigue", "Gossip", "Need for Alone Time"]),
            upCore: ("和朋友或同事一起庆祝，气氛很好，大家都很开心。", "和朋友或同事一起慶祝，氣氛很好，大家都很開心。", "Celebrating with friends or colleagues. The mood is warm and everyone is happy."),
            revCore: ("聚会太多，或是身边的闲话让你累了。给自己留点独处的时间。", "聚會太多，或是身邊的閒話讓你累了。給自己留點獨處的時間。", "Too many gatherings or too much gossip has worn you out. Make room for time alone."),
            upAdvice: ("主动约朋友见面，一起分享好消息。", "主動約朋友見面，一起分享好消息。", "Invite friends to get together and share good news."),
            revAdvice: ("少参加没意义的应酬，把时间留给懂你的人。", "少參加沒意義的應酬，把時間留給懂你的人。", "Skip pointless social events and spend time with people who really get you.")
        ),
        MinorSeed(
            suit: .cups, number: 4, polarity: .neutral,
            upKW: (["兴致低落", "不满足", "错过机会"], ["興致低落", "不滿足", "錯過機會"], ["Apathy", "Dissatisfaction", "Missed Chance"]),
            revKW: (["重拾兴致", "走出沉闷", "看见新机"], ["重拾興致", "走出沈悶", "看見新機"], ["Renewed Interest", "Moving On", "Seeing Options"]),
            upCore: ("你对眼前的事提不起劲，觉得生活有点闷。可能有机会就在旁边，但你没注意到。", "你對眼前的事提不起勁，覺得生活有點悶。可能有機會就在旁邊，但你沒注意到。", "You feel bored or unmotivated, and you may be missing an opportunity right next to you."),
            revCore: ("你的兴致回来了，愿意开始看看外面的新机会。", "你的興致回來了，願意開始看看外面的新機會。", "Your interest is coming back, and you're willing to look at new options."),
            upAdvice: ("停下来看看周围，有没有被你忽略的好事。", "停下來看看周圍，有沒有被你忽略的好事。", "Stop and look around for good things you've been overlooking."),
            revAdvice: ("做一件小的新尝试，让生活有点变化。", "做一件小的新嘗試，讓生活有點變化。", "Try one small new thing to bring some change into your routine.")
        ),
        MinorSeed(
            suit: .cups, number: 5, polarity: .no,
            upKW: (["遗憾失落", "情绪释放", "身后尚存"], ["遺憾失落", "情緒釋放", "身後尚存"], ["Grief", "Regret", "Remaining Blessings"]),
            revKW: (["释怀疗愈", "转身向前", "重拾希望"], ["釋懷療癒", "轉身向前", "重拾希望"], ["Acceptance", "Moving Forward", "Healing"]),
            upCore: ("你为失去的东西难过，这很正常。但身边还有值得珍惜的东西。", "你為失去的東西難過，這很正常。但身邊還有值得珍惜的東西。", "You're grieving something you lost, and that's natural. But you still have things worth valuing."),
            revCore: ("难过慢慢变淡，你开始能接受发生的事，也能看到新的路。", "難過慢慢變淡，你開始能接受發生的事，也能看到新的路。", "The sadness is fading. You're starting to accept what happened and see a new path."),
            upAdvice: ("允许自己难过一阵子，然后看看还剩下什么。", "允許自己難過一陣子，然後看看還剩下什麼。", "Let yourself feel sad for a while, then look at what you still have."),
            revAdvice: ("把注意力放到现在和未来，慢慢走出来。", "把注意力放到現在和未來，慢慢走出來。", "Put your focus on now and the future, and move on slowly.")
        ),
        MinorSeed(
            suit: .cups, number: 6, polarity: .yes,
            upKW: (["怀旧", "童年回忆", "善意"], ["懷舊", "童年回憶", "善意"], ["Nostalgia", "Childhood Memories", "Kindness"]),
            revKW: (["活在过去", "放下回忆", "面向现在"], ["活在過去", "放下回憶", "面向現在"], ["Living in the Past", "Letting Go", "Focusing on Now"]),
            upCore: ("想起了以前的人和事，可能会收到旧友的消息，或有人帮你一把。", "想起了以前的人和事，可能會收到舊友的消息，或有人幫你一把。", "You think back on people and moments from the past. An old friend may reach out, or someone may help."),
            revCore: ("回忆很美，但别总活在过去。带着那份温暖，往前走。", "回憶很美，但別總活在過去。帶著那份溫暖，往前走。", "Memories are lovely, but don't keep living in them. Carry the warmth forward."),
            upAdvice: ("联络一下老朋友，或做一件小时候喜欢的事。", "聯絡一下老朋友，或做一件小時候喜歡的事。", "Reach out to an old friend or do something you loved as a kid."),
            revAdvice: ("感谢过去，把心思放回今天。", "感謝過去，把心思放回今天。", "Be thankful for the past and bring your attention back to today.")
        ),
        MinorSeed(
            suit: .cups, number: 7, polarity: .neutral,
            upKW: (["很多选择", "幻想", "分辨真假"], ["很多選擇", "幻想", "分辨真假"], ["Many Options", "Daydreams", "Telling Apart"]),
            revKW: (["看清现实", "做出选择", "务实"], ["看清現實", "做出選擇", "務實"], ["Seeing Clearly", "Making a Choice", "Being Practical"]),
            upCore: ("眼前有很多选项，有些看起来很诱人。先分清哪些是真的，哪些只是幻想。", "眼前有很多選項，有些看起來很誘人。先分清哪些是真的，哪些只是幻想。", "There are many tempting options in front of you. Figure out which are real and which are just fantasies."),
            revCore: ("你看清了哪个选择是现实的，也愿意为它下决心。", "你看清了哪個選擇是現實的，也願意為它下決心。", "You can see which option is realistic, and you're ready to commit to it."),
            upAdvice: ("列出选项，划掉不现实的，只留下真正想要的。", "列出選項，劃掉不現實的，只留下真正想要的。", "List your options, cross out the unrealistic ones, and keep the ones you truly want."),
            revAdvice: ("选定一个方向，马上开始行动。", "選定一個方向，馬上開始行動。", "Pick one direction and start acting on it now.")
        ),
        MinorSeed(
            suit: .cups, number: 8, polarity: .neutral,
            upKW: (["离开", "寻找更多", "放下不满"], ["離開", "尋找更多", "放下不滿"], ["Walking Away", "Seeking More", "Leaving Behind"]),
            revKW: (["留下来", "害怕改变", "犹豫"], ["留下來", "害怕改變", "猶豫"], ["Staying Put", "Fear of Change", "Hesitation"]),
            upCore: ("你对现在的状况不再满足，想离开，去找更有意义的东西。", "你對現在的狀況不再滿足，想離開，去找更有意義的東西。", "You're no longer satisfied with where you are and want to leave to find something more meaningful."),
            revCore: ("你在想要不要离开，也可能是因为害怕改变，所以一直犹豫。", "你在想要不要離開，也可能是因為害怕改變，所以一直猶豫。", "You're deciding whether to leave, and fear of change may be why you keep hesitating."),
            upAdvice: ("想清楚你真正想要的，再做决定。", "想清楚你真正想要的，再做決定。", "Be clear about what you want, then make the decision."),
            revAdvice: ("找出留下的原因是不是出于害怕，然后诚实面对。", "找出留下的原因是不是出於害怕，然後誠實面對。", "Check whether staying is out of fear, and be honest with yourself.")
        ),
        MinorSeed(
            suit: .cups, number: 9, polarity: .yes,
            upKW: (["心愿达成", "满足", "知足"], ["心願達成", "滿足", "知足"], ["Wish Fulfilled", "Contentment", "Gratitude"]),
            revKW: (["表面满足", "心里仍空", "需要调整"], ["表面滿足", "心裡仍空", "需要調整"], ["Surface Satisfaction", "Still Something Missing", "Adjusting Expectations"]),
            upCore: ("你想要的东西差不多都有了，心里很满足。这是一张很好的牌。", "你想要的東西差不多都有了，心裡很滿足。這是一張很好的牌。", "You have most of what you wanted and feel content. This is a good sign."),
            revCore: ("东西看起来都不差，但你还是觉得少了点什么。想想真正缺的是什么。", "東西看起來都不差，但你還是覺得少了點什麼。想想真正缺的是什麼。", "Things look fine on the surface, but something still feels missing. Think about what it is."),
            upAdvice: ("好好享受现在的成果，也谢谢帮助你的人。", "好好享受現在的成果，也謝謝幫助你的人。", "Enjoy what you've achieved and thank the people who helped you get there."),
            revAdvice: ("问问自己，除了外在的成果，你真正想要的是什么。", "問問自己，除了外在的成果，你真正想要的是什麼。", "Ask yourself what you truly want beyond outward success.")
        ),
        MinorSeed(
            suit: .cups, number: 10, polarity: .yes,
            upKW: (["家庭和睦", "情感圆满", "安稳"], ["家庭和睦", "情感圓滿", "安穩"], ["Family Harmony", "Emotional Fulfillment", "Peace"]),
            revKW: (["关系有摩擦", "期待太高", "修复关系"], ["關係有摩擦", "期待太高", "修復關係"], ["Friction", "Unrealistic Expectations", "Repairing Ties"]),
            upCore: ("家人或爱人之间有稳定的感情，生活安稳，也有归属感。", "家人或愛人之間有穩定的感情，生活安穩，也有歸屬感。", "Your family or partner gives you steady love and a sense of belonging."),
            revCore: ("关系里有些摩擦，或者你对关系的期待太高。别追求完美，踏实相处就好。", "關係裡有些摩擦，或者你對關係的期待太高。別追求完美，踏實相處就好。", "There's some friction, or your expectations are too high. Aim for real, not perfect."),
            upAdvice: ("珍惜身边的人，把感谢和爱说出口。", "珍惜身邊的人，把感謝和愛說出口。", "Cherish the people close to you and say your thanks and love out loud."),
            revAdvice: ("用真诚的聊天修补小的隔阂。", "用真誠的聊天修補小的隔閡。", "Fix small rifts with an honest conversation.")
        ),
        MinorSeed(
            suit: .cups, number: 11, polarity: .yes,
            upKW: (["温柔灵光", "浪漫消息", "直觉萌芽"], ["溫柔靈光", "浪漫訊息", "直覺萌芽"], ["Sweet Message", "Creative Intuition", "Wonder"]),
            revKW: (["情绪化", "太敏感", "逃避现实"], ["情緒化", "太敏感", "逃避現實"], ["Moody", "Escapism", "Emotional Vulnerability"]),
            upCore: ("你可能会收到让人心动的消息，或有个温柔的灵感冒出来。", "你可能會收到讓人心動的消息，或有個溫柔的靈感冒出來。", "You may get a sweet message or a gentle creative idea."),
            revCore: ("情绪容易起伏，别人一句话就让你多想。先接住自己的感觉，再看事实。", "情緒容易起伏，別人一句話就讓你多想。先接住自己的感覺，再看事實。", "Your feelings swing easily, and a small comment can set you off. Acknowledge the feeling, then check the facts."),
            upAdvice: ("留意心里的小直觉，并且温柔地回应它。", "留意心裡的小直覺，並且溫柔地回應它。", "Notice your small intuitions and respond to them gently."),
            revAdvice: ("别因为一时的情绪就下判断，先冷静一下。", "別因為一時的情緒就下判斷，先冷靜一下。", "Don't judge based on one mood. Calm down first.")
        ),
        MinorSeed(
            suit: .cups, number: 12, polarity: .yes,
            upKW: (["浪漫邀约", "理想", "温柔行动"], ["浪漫邀約", "理想", "溫柔行動"], ["Romantic Invitation", "Idealism", "Gentle Action"]),
            revKW: (["理想落空", "善变", "空想"], ["理想落空", "善變", "空想"], ["Let Down Ideals", "Fickle", "Empty Promises"]),
            upCore: ("有人可能向你表达心意，或你自己也有一份浪漫的想法想去实现。", "有人可能向你表達心意，或你自己也有一份浪漫的想法想去實現。", "Someone may express their feelings to you, or you have a romantic idea you want to pursue."),
            revCore: ("你可能想得太美，或者说得多做得少。落到实际行动，才能让人信服。", "你可能想得太美，或者說得多做得少。落到實際行動，才能讓人信服。", "You may be idealizing too much or talking more than doing. Real actions build trust."),
            upAdvice: ("用行动表达你的心意，让对方感到你是认真的。", "用行動表達你的心意，讓對方感到你是認真的。", "Show your feelings through actions so the other person knows you're sincere."),
            revAdvice: ("把美好的想法变成具体的小行动。", "把美好的想法變成具體的小行動。", "Turn your lovely ideas into small, concrete actions.")
        ),
        MinorSeed(
            suit: .cups, number: 13, polarity: .yes,
            upKW: (["深邃共情", "温柔治愈", "澄明直觉"], ["深邃共情", "溫柔治癒", "澄明直覺"], ["Deep Empathy", "Intuitive Grace", "Emotional Wisdom"]),
            revKW: (["共情过载", "边界模糊", "情绪透支"], ["共情過載", "邊界模糊", "情緒透支"], ["Emotional Overload", "Poor Boundaries", "Martyrdom"]),
            upCore: ("你很懂别人的感受，能让身边的人安心。也能听见自己内心的声音。", "你很懂別人的感受，能讓身邊的人安心。也能聽見自己內心的聲音。", "You understand others' feelings and make people feel safe. You also hear your own inner voice."),
            revCore: ("你承受了太多别人的情绪，自己也累了。要记得给自己留一点界限。", "你承受了太多別人的情緒，自己也累了。要記得給自己留一點界限。", "You've taken on too many others' emotions and you're tired. Remember to set some limits."),
            upAdvice: ("相信你的直觉，用温柔的方式陪伴别人。", "相信你的直覺，用溫柔的方式陪伴別人。", "Trust your intuition and support others gently."),
            revAdvice: ("照顾别人之前，先照顾好自己。", "照顧別人之前，先照顧好自己。", "Take care of yourself before you take care of others.")
        ),
        MinorSeed(
            suit: .cups, number: 14, polarity: .yes,
            upKW: (["情绪稳定", "成熟", "体谅"], ["情緒穩定", "成熟", "體諒"], ["Emotional Maturity", "Calm Counsel", "Consideration"]),
            revKW: (["压抑情绪", "时冷时热", "憋在心里"], ["壓抑情緒", "時冷時熱", "憋在心裡"], ["Suppressed Feelings", "Mood Swings", "Bottling Up"]),
            upCore: ("你情绪稳，能包容别人，也能在复杂的局面里保持冷静。", "你情緒穩，能包容別人，也能在複雜的局面裡保持冷靜。", "You stay steady emotionally, are understanding, and can stay calm in complicated situations."),
            revCore: ("你习惯把情绪压在心里，表面平静，内心却不太好受。找个安全的地方说出来。", "你習慣把情緒壓在心裡，表面平靜，內心卻不太好受。找個安全的地方說出來。", "You tend to keep feelings hidden behind a calm face. Find a safe place to say what's on your mind."),
            upAdvice: ("用平和、体谅的心态处理分歧。", "用平和、體諒的心態處理分歧。", "Handle disagreements with calm and understanding."),
            revAdvice: ("坦诚说出感受，情绪不必一直憋着。", "坦誠說出感受，情緒不必一直憋著。", "Share your feelings honestly instead of holding them in.")
        ),
    ]

    // MARK: - 14 Swords (Air)
    private static let swordsSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .swords, number: 1, polarity: .yes,
            upKW: (["想法清楚", "看清真相", "果断"], ["想法清楚", "看清真相", "果斷"], ["Clear Thinking", "Seeing the Truth", "Decisiveness"]),
            revKW: (["思路乱", "话说得太重", "判断不清"], ["思路亂", "話說得太重", "判斷不清"], ["Muddled Thinking", "Harsh Words", "Unclear Judgment"]),
            upCore: ("你的思路清楚，能抓住重点，适合做决定或解决难题。", "你的思路清楚，能抓住重點，適合做決定或解決難題。", "Your thinking is clear and you can catch the key point. Good for decisions and tough problems."),
            revCore: ("想法很多、很乱，或者话说得太急太重。先停下来理一理。", "想法很多、很亂，或者話說得太急太重。先停下來理一理。", "Too many thoughts and too much noise. Pause and sort them out before you speak."),
            upAdvice: ("抓住最重要的问题，直接做出判断。", "抓住最重要的問題，直接做出判斷。", "Focus on the most important question and make a clear call."),
            revAdvice: ("把想法写下来，理清楚再开口。", "把想法寫下來，理清楚再開口。", "Write your thoughts down and sort them before you speak.")
        ),
        MinorSeed(
            suit: .swords, number: 2, polarity: .neutral,
            upKW: (["僵持", "暂时回避", "犹豫不决"], ["僵持", "暫時迴避", "猶豫不決"], ["Stalemate", "Avoiding Choice", "Undecided"]),
            revKW: (["看清真相", "打破僵局", "面对选择"], ["看清真相", "打破僵局", "面對選擇"], ["Seeing the Truth", "Breaking the Stalemate", "Facing the Choice"]),
            upCore: ("你在两个选择之间卡住了，先暂时不看、不选，但拖久了问题还是在。", "你在兩個選擇之間卡住了，先暫時不看、不選，但拖久了問題還是在。", "You're stuck between two choices and avoiding it for now. The issue will still be there later."),
            revCore: ("你已经没办法再逃避了，需要看清事实，做出选择。", "你已經沒辦法再逃避了，需要看清事實，做出選擇。", "You can't avoid it anymore. Look at the facts and make a choice."),
            upAdvice: ("收集缺少的关键信息，然后做决定。", "收集缺少的關鍵資訊，然後做決定。", "Gather the key information you're missing, then decide."),
            revAdvice: ("既然已经看清楚了，就别再拖。", "既然已經看清楚了，就別再拖。", "Now that you can see it clearly, don't keep putting it off.")
        ),
        MinorSeed(
            suit: .swords, number: 3, polarity: .no,
            upKW: (["心痛", "伤心", "说出真话"], ["心痛", "傷心", "說出真話"], ["Heartbreak", "Hurt", "Painful Truth"]),
            revKW: (["伤口愈合", "走出阴影", "原谅"], ["傷口癒合", "走出陰影", "原諒"], ["Healing", "Moving Past It", "Forgiveness"]),
            upCore: ("一个让人难过的事实摆在眼前，心里很痛。但诚实面对，是康复的起点。", "一個讓人難過的事實擺在眼前，心裡很痛。但誠實面對，是康復的起點。", "A painful truth is in front of you. It hurts, but facing it honestly is where healing starts."),
            revCore: ("最痛的时刻已经过去，你慢慢开始好起来，也愿意原谅自己或别人。", "最痛的時刻已經過去，你慢慢開始好起來，也願意原諒自己或別人。", "The worst of the pain has passed. You're starting to heal and may be ready to forgive."),
            upAdvice: ("允许自己难过，别硬撑着装没事。", "允許自己難過，別硬撐著裝沒事。", "Let yourself feel the hurt instead of pretending it's fine."),
            revAdvice: ("不必一直回想伤心的事，慢慢往前走。", "不必一直回想傷心的事，慢慢往前走。", "You don't need to keep replaying the hurt. Move forward slowly.")
        ),
        MinorSeed(
            suit: .swords, number: 4, polarity: .neutral,
            upKW: (["休息", "养精蓄锐", "暂停"], ["休息", "養精蓄銳", "暫停"], ["Rest", "Recharging", "Pause"]),
            revKW: (["重新出发", "休息不够", "要回到行动"], ["重新出發", "休息不夠", "要回到行動"], ["Coming Back", "Not Enough Rest", "Back to Action"]),
            upCore: ("你需要停下来休息。先让身心缓一缓，再决定下一步。", "你需要停下來休息。先讓身心緩一緩，再決定下一步。", "You need to stop and rest. Let your body and mind recover before deciding the next move."),
            revCore: ("休息得差不多了，可以慢慢回到工作。别一下子太满。", "休息得差不多了，可以慢慢回到工作。別一下子太滿。", "You've rested enough to return to work. Ease back in and don't overload yourself."),
            upAdvice: ("今天早点睡，远离手机和焦虑的事。", "今天早點睡，遠離手機和焦慮的事。", "Go to bed earlier and step away from screens and worries today."),
            revAdvice: ("循序渐进地恢复节奏，别一次全压上。", "循序漸進地恢復節奏，別一次全壓上。", "Build back your pace gradually instead of jumping straight into full load.")
        ),
        MinorSeed(
            suit: .swords, number: 5, polarity: .no,
            upKW: (["赢了争执输了情", "意气之争", "及时止战"], ["贏了爭執輸了情", "意氣之爭", "及時止戰"], ["Winning at a Cost", "Ego Clash", "Pick Your Battles"]),
            revKW: (["握手言和", "放下执拗", "远离是非"], ["握手言和", "放下執拗", "遠離是非"], ["Making Peace", "Dropping Pride", "Walking Away"]),
            upCore: ("就算赢了这场争论，关系可能也受伤了。想想这场仗是不是值得打。", "就算贏了這場爭論，關係可能也受傷了。想想這場仗是不是值得打。", "Even if you win this argument, the relationship may be hurt. Ask whether this fight is worth it."),
            revCore: ("你决定放下争执，或者跟对方和好，关系可以慢慢修复。", "你決定放下爭執，或者跟對方和好，關係可以慢慢修復。", "You're letting go of the fight or making peace, and the relationship can slowly heal."),
            upAdvice: ("先问自己：我是想解决问题，还是只想赢？", "先問自己：我是想解決問題，還是只想贏？", "Ask yourself whether you want to solve the problem or just win."),
            revAdvice: ("放下面子，把精力放到更重要的事情上。", "放下面子，把精力放到更重要的事情上。", "Let go of pride and put your energy into what matters more.")
        ),
        MinorSeed(
            suit: .swords, number: 6, polarity: .yes,
            upKW: (["离开困境", "平稳过渡", "慢慢好转"], ["離開困境", "平穩過渡", "慢慢好轉"], ["Leaving Hard Times", "Smooth Transition", "Gradual Improvement"]),
            revKW: (["旧事牵扯", "过渡缓慢", "带伤前行"], ["舊事牽扯", "過渡緩慢", "帶傷前行"], ["Lingering Baggage", "Slow Transition", "Carrying Weight"]),
            upCore: ("你正在离开困难的阶段，前面的路比较平稳。", "你正在離開困難的階段，前面的路比較平穩。", "You're leaving a hard stretch, and the road ahead is calmer."),
            revCore: ("有些旧烦恼还没放下，过渡得比较慢。慢慢来，一点一点放下。", "有些舊煩惱還沒放下，過渡得比較慢。慢慢來，一點一點放下。", "Some old worries are still with you, so the transition is slow. Let go a little at a time."),
            upAdvice: ("相信你在往好的方向走，一步步来。", "相信你在往好的方向走，一步步來。", "Trust that you're moving in the right direction, one step at a time."),
            revAdvice: ("别急，把旧包袱一件件放下。", "別急，把舊包袱一件件放下。", "Take your time and set down old burdens one by one.")
        ),
        MinorSeed(
            suit: .swords, number: 7, polarity: .neutral,
            upKW: (["灵活应对", "独立策略", "留意隐情"], ["靈活應對", "獨立策略", "留意隱情"], ["Clever Tactics", "Discretion", "Hidden Move"]),
            revKW: (["坦诚面对", "心虚不安", "回归光明"], ["坦誠面對", "心虛不安", "回歸光明"], ["Coming Clean", "Imposter Syndrome", "Rethinking Tactics"]),
            upCore: ("你可能会靠巧思绕过难题，但要留意身边是否有人在暗中打算盘。", "你可能會靠巧思繞過難題，但要留意身邊是否有人在暗中打算盤。", "You may find a clever way around a problem. Watch for hidden motives around you."),
            revCore: ("绕弯子的做法行不通，把事情摊开说，反而轻松。", "繞彎子的做法行不通，把事情攤開說，反而輕鬆。", "Workarounds won't last. Being open is easier in the end."),
            upAdvice: ("用巧妙的方法解决问题，但也要守住诚信。", "用巧妙的方法解決問題，但也要守住誠信。", "Solve problems smartly, but keep your integrity."),
            revAdvice: ("坦率做事，不必靠小手段。", "坦率做事，不必靠小手段。", "Act openly. You don't need shortcuts.")
        ),
        MinorSeed(
            suit: .swords, number: 8, polarity: .no,
            upKW: (["受困", "自我限制", "想太多"], ["受困", "自我限制", "想太多"], ["Feeling Trapped", "Self-Limiting", "Overthinking"]),
            revKW: (["解开束缚", "重新看清", "拿回主动"], ["解開束縛", "重新看清", "拿回主動"], ["Breaking Free", "New Perspective", "Taking Back Control"]),
            upCore: ("你觉得自己被困住了，但很多限制其实是自己想出来的。", "你覺得自己被困住了，但很多限制其實是自己想出來的。", "You feel trapped, but many of the limits are ones you've built in your own head."),
            revCore: ("你开始看清真正的处境，发现出口其实一直都在。", "你開始看清真正的處境，發現出口其實一直都在。", "You're seeing your situation more clearly and realizing the way out has been there all along."),
            upAdvice: ("挑战一个「我做不到」的想法，试着走一小步。", "挑戰一個「我做不到」的想法，試著走一小步。", "Question one 'I can't' thought and take one small step."),
            revAdvice: ("走出旧的想法，勇敢地去试。", "走出舊的想法，勇敢地去試。", "Step out of old thinking and try something new.")
        ),
        MinorSeed(
            suit: .swords, number: 9, polarity: .no,
            upKW: (["焦虑", "夜里胡思乱想", "担心过度"], ["焦慮", "夜裡胡思亂想", "擔心過度"], ["Anxiety", "Nighttime Worry", "Overthinking"]),
            revKW: (["走出焦虑", "说出心事", "看到曙光"], ["走出焦慮", "說出心事", "看到曙光"], ["Easing Anxiety", "Sharing Worries", "Light Ahead"]),
            upCore: ("你晚上睡不好，脑子里全是担心。很多担心的事其实不会发生。", "你晚上睡不好，腦子裡全是擔心。很多擔心的事其實不會發生。", "You're lying awake with worries. Many of the things you fear won't actually happen."),
            revCore: ("焦虑在慢慢松开，把心事说出来，压力会轻很多。", "焦慮在慢慢鬆開，把心事說出來，壓力會輕很多。", "The anxiety is easing. Saying your worries out loud will make them lighter."),
            upAdvice: ("晚上别再一直想，天亮了再看事实。", "晚上別再一直想，天亮了再看事實。", "Stop replaying worries at night. Look at the facts in the morning."),
            revAdvice: ("找一个信任的人聊聊，睡得会更踏实。", "找一個信任的人聊聊，睡得會更踏實。", "Talk to someone you trust and you'll sleep more easily.")
        ),
        MinorSeed(
            suit: .swords, number: 10, polarity: .no,
            upKW: (["谷底翻篇", "彻底终结", "破晓在即"], ["谷底翻篇", "徹底終結", "破曉在即"], ["Rock Bottom Closure", "Finality", "Dawn Ahead"]),
            revKW: (["劫后复苏", "走出低谷", "重获新生"], ["劫後復甦", "走出低谷", "重獲新生"], ["Recovery", "Rising Again", "Resilience"]),
            upCore: ("一件让人很累的事终于结束了。最坏的部分已经过去，你可以停下来喘口气。", "一件讓人很累的事終於結束了。最壞的部分已經過去，你可以停下來喘口氣。", "A draining situation has finally ended. The worst is over, and you can finally breathe."),
            revCore: ("你从低谷里慢慢站起来，身体和心理都在恢复。", "你從低谷裡慢慢站起來，身體和心理都在恢復。", "You're slowly getting up from a low point. Body and mind are both recovering."),
            upAdvice: ("接受结束，不再去救已经结束的事。", "接受結束，不再去救已經結束的事。", "Accept the ending and stop trying to save what's already over."),
            revAdvice: ("轻轻拍掉身上的灰，带着经验重新开始。", "輕輕拍掉身上的灰，帶著經驗重新開始。", "Brush yourself off and start again with what you've learned.")
        ),
        MinorSeed(
            suit: .swords, number: 11, polarity: .yes,
            upKW: (["敏锐好奇", "求知探索", "机智洞察"], ["敏銳好奇", "求知探索", "機智洞察"], ["Sharp Curiosity", "Alert Mind", "Fresh Ideas"]),
            revKW: (["心直口快", "流言杂音", "思绪跳跃"], ["心直口快", "流言雜音", "思緒跳躍"], ["Hasty Speech", "Scattered Logic", "Cynicism"]),
            upCore: ("你脑子转得快，爱提问，也容易发现别人没注意的细节。适合学习和收集信息。", "你腦子轉得快，愛提問，也容易發現別人沒注意的細節。適合學習和收集資訊。", "Your mind is quick and you ask good questions. You notice details others miss. Good for learning and gathering information."),
            revCore: ("说话太直，或者消息看太多，容易被带偏。先确认事实再回应。", "說話太直，或者消息看太多，容易被帶偏。先確認事實再回應。", "You may speak too bluntly or take in too much information. Verify before reacting."),
            upAdvice: ("保持好奇，多问几个为什么。", "保持好奇，多問幾個為什麼。", "Stay curious and ask why a few more times."),
            revAdvice: ("说话前先想一想，语气放温和一点。", "說話前先想一想，語氣放溫和一點。", "Think before you speak and soften your tone.")
        ),
        MinorSeed(
            suit: .swords, number: 12, polarity: .yes,
            upKW: (["迅速行动", "直接", "高效"], ["迅速行動", "直接", "高效"], ["Quick Action", "Directness", "Efficiency"]),
            revKW: (["急躁", "不顾感受", "盲目求快"], ["急躁", "不顧感受", "盲目求快"], ["Impatience", "Ignoring Feelings", "Rushing Blindly"]),
            upCore: ("你想快速解决问题，行动和判断都很果断，适合推进紧急的事。", "你想快速解決問題，行動和判斷都很果斷，適合推進緊急的事。", "You want to solve problems fast and your decisions are firm. Good for urgent matters."),
            revCore: ("你太急了，说话和做事都可能伤到别人，或者漏掉细节。", "你太急了，說話和做事都可能傷到別人，或者漏掉細節。", "You're moving too fast. You may hurt someone or miss details."),
            upAdvice: ("直接切入重点，但说话做事都照顾一下对方的感受。", "直接切入重點，但說話做事都照顧一下對方的感受。", "Get to the point, but consider how others will feel."),
            revAdvice: ("放慢一点，检查细节后再行动。", "放慢一點，檢查細節後再行動。", "Slow down and check the details before you act.")
        ),
        MinorSeed(
            suit: .swords, number: 13, polarity: .neutral,
            upKW: (["独立", "边界清楚", "看得透"], ["獨立", "邊界清楚", "看得透"], ["Independence", "Clear Boundaries", "Sharp Insight"]),
            revKW: (["太冷", "太苛刻", "心防太重"], ["太冷", "太苛刻", "心防太重"], ["Coldness", "Harsh Judgment", "Guarded"]),
            upCore: ("你有自己的判断，能看透别人，也守得住自己的边界。", "你有自己的判斷，能看透別人，也守得住自己的邊界。", "You have your own judgment, can see through people, and hold your boundaries."),
            revCore: ("你防备太多，说话可能显得冷，或是对别人太挑剔。适当放松一点。", "你防備太多，說話可能顯得冷，或是對別人太挑剔。適當放鬆一點。", "You're guarding yourself too much, and your words may come across as cold or critical. Ease up a bit."),
            upAdvice: ("说实话，但要温和，也要守住底线。", "說實話，但要溫和，也要守住底線。", "Be honest, but gentle, and keep your limits."),
            revAdvice: ("让自己的心柔软一点，理性和温情可以并存。", "讓自己的心柔軟一點，理性和溫情可以並存。", "Let yourself soften a little. Logic and warmth can work together.")
        ),
        MinorSeed(
            suit: .swords, number: 14, polarity: .yes,
            upKW: (["理性", "公正", "判断清楚"], ["理性", "公正", "判斷清楚"], ["Logic", "Fairness", "Clear Judgment"]),
            revKW: (["太死板", "太挑剔", "不听别人"], ["太死板", "太挑剔", "不聽別人"], ["Too Rigid", "Too Critical", "Not Listening"]),
            upCore: ("你做判断时讲道理、不带偏见，适合处理复杂或需要公正的事。", "你做判斷時講道理、不帶偏見，適合處理複雜或需要公正的事。", "You judge with logic and without bias. Good for complex matters that need fairness."),
            revCore: ("规则讲得太死，或者太相信自己的看法，就听不进别人的意见了。", "規則講得太死，或者太相信自己的看法，就聽不進別人的意見了。", "Sticking too rigidly to rules, or being too sure of yourself, can make you miss other views."),
            upAdvice: ("用清楚的标准和公平的原则做决定。", "用清楚的標準和公平的原則做決定。", "Make decisions using clear standards and fair principles."),
            revAdvice: ("在讲道理之外，也多听听别人的感受。", "在講道理之外，也多聽聽別人的感受。", "Besides reasoning, also listen to how others feel.")
        ),
    ]

    // MARK: - 14 Pentacles (Earth)
    private static let pentaclesSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .pentacles, number: 1, polarity: .yes,
            upKW: (["丰盛种子", "务实新机", "稳固开端"], ["豐盛種子", "務實新機", "穩固開端"], ["Prosperous Seed", "Tangible Opportunity", "Grounded Start"]),
            revKW: (["错失良机", "根基未稳", "短视急利"], ["錯失良機", "根基未穩", "短視急利"], ["Missed Chance", "Shaky Ground", "Delayed Yield"]),
            upCore: ("一个实在的机会出现了，可能是赚钱、学习或健康上的好开始。", "一個實在的機會出現了，可能是賺錢、學習或健康上的好開始。", "A real opportunity has appeared, maybe for income, learning, or health."),
            revCore: ("机会出现了，但基础还不够扎实。先把准备做好再投入。", "機會出現了，但基礎還不夠紮實。先把準備做好再投入。", "The chance is there, but your groundwork isn't solid yet. Prepare before you commit."),
            upAdvice: ("抓住这个机会，认真规划第一步。", "抓住這個機會，認真規劃第一步。", "Seize this chance and plan the first step carefully."),
            revAdvice: ("先确认可行性和预算，再开始。", "先確認可行性和預算，再開始。", "Check the feasibility and budget before you start.")
        ),
        MinorSeed(
            suit: .pentacles, number: 2, polarity: .yes,
            upKW: (["兼顾", "灵活应对", "平衡"], ["兼顧", "靈活應對", "平衡"], ["Juggling", "Flexibility", "Balance"]),
            revKW: (["忙不过来", "顾此失彼", "收支失衡"], ["忙不過來", "顧此失彼", "收支失衡"], ["Overwhelmed", "Dropping Balls", "Money Out of Balance"]),
            upCore: ("你手上同时有好几件事，只要节奏调好，就能应付得过来。", "你手上同時有好幾件事，只要節奏調好，就能應付得過來。", "You have several things going at once. With the right rhythm, you can handle them all."),
            revCore: ("事情太多，顾不过来，钱和时间都有点失控。先砍掉次要的事。", "事情太多，顧不過來，錢和時間都有點失控。先砍掉次要的事。", "Too much at once. Money and time are slipping. Cut the less important tasks first."),
            upAdvice: ("排好优先顺序，一次只处理一两件事。", "排好優先順序，一次只處理一兩件事。", "Set priorities and handle one or two things at a time."),
            revAdvice: ("先停下来列清单，把非做不可的事先做完。", "先停下來列清單，把非做不可的事先做完。", "Stop and make a list. Finish the must-do items first.")
        ),
        MinorSeed(
            suit: .pentacles, number: 3, polarity: .yes,
            upKW: (["团队合作", "专业", "认真做事"], ["團隊合作", "專業", "認真做事"], ["Teamwork", "Skill", "Quality Work"]),
            revKW: (["合作不顺", "各做各的", "马虎"], ["合作不順", "各做各的", "馬虎"], ["Poor Teamwork", "Working Alone", "Careless"]),
            upCore: ("和同事一起做事，各自的专业都能发挥，成果比较好。", "和同事一起做事，各自的專業都能發揮，成果比較好。", "Working with colleagues, each person's skill counts, and the result is better."),
            revCore: ("分工不清楚，或是有人做事马虎。先把标准和分工说清楚。", "分工不清楚，或是有人做事馬虎。先把標準和分工說清楚。", "Roles are unclear or someone is careless. Clarify the standards and who does what."),
            upAdvice: ("尊重大家的专业，把细节做好。", "尊重大家的專業，把細節做好。", "Respect everyone's expertise and take care of the details."),
            revAdvice: ("开个会对齐一下目标和质量要求。", "開個會對齊一下目標和品質要求。", "Hold a quick meeting to agree on goals and quality standards.")
        ),
        MinorSeed(
            suit: .pentacles, number: 4, polarity: .neutral,
            upKW: (["稳健守成", "财务安全", "克制谨慎"], ["穩健守成", "財務安全", "克制謹慎"], ["Security", "Conservation", "Holding Tight"]),
            revKW: (["适度松手", "打破匮乏感", "流通生机"], ["適度鬆手", "打破匱乏感", "流通生機"], ["Loosening Grip", "Generosity", "Financial Flow"]),
            upCore: ("稳稳护住手里的积累，能带来安全感。但也留意别因为太保守，把钱和机会都锁死了。", "穩穩護住手裡的積累，能帶來安全感。但也留意別因為太保守，把錢和機會都鎖死了。", "Prudent saving protects stability, yet clutching too tightly blocks fresh circulation."),
            revCore: ("你开始放下对失去的紧绷恐惧，适度分享或花一点钱在生活上，反而让生活更宽裕。", "你開始放下對失去的緊繃恐懼，適度分享或花一點錢在生活上，反而讓生活更寬裕。", "Releasing scarcity fear allows healthy exchange, while still guarding your budget."),
            upAdvice: ("守住核心的安全垫，同时让资源适度流动。", "守住核心的安全墊，同時讓資源適度流動。", "Balance wise stewardship with openhanded trust."),
            revAdvice: ("区分理性节俭和匮乏焦虑，放松一点。", "區分理性節儉和匱乏焦慮，放鬆一點。", "Let go of rigid clinging while keeping sensible reserves.")
        ),
        MinorSeed(
            suit: .pentacles, number: 5, polarity: .no,
            upKW: (["短暂匮乏", "寻求互助", "抬头见光"], ["短暫匱乏", "尋求互助", "抬頭見光"], ["Temporary Hardship", "Seeking Support", "Warm Window"]),
            revKW: (["走出寒冬", "转机回暖", "重获援手"], ["走出寒冬", "轉機回暖", "重獲援手"], ["Recovery", "Accepting Help", "Warming Up"]),
            upCore: ("风雪虽冷，但身边其实有温暖的地方亮着灯。别因为骄傲或不好意思，就拒绝伸手求助。", "風雪雖冷，但身邊其實有溫暖的地方亮著燈。別因為驕傲或不好意思，就拒絕伸手求助。", "Even in winter chill, a warm sanctuary glows right beside you. Ask for support."),
            revCore: ("最吃紧的低潮正在过去，实际的帮助、财务回暖和信心，正一步步回来。", "最吃緊的低潮正在過去，實際的幫助、財務回暖和信心，正一步步回來。", "Hardship eases as practical solutions and supportive allies appear."),
            upAdvice: ("抬头推开身旁那扇温暖的门，你并不孤单。", "抬頭推開身旁那扇溫暖的門，你並不孤單。", "Reach out to available allies instead of enduring cold alone."),
            revAdvice: ("珍惜回暖的转机，稳步重建你的物质和心理安全感。", "珍惜回暖的轉機，穩步重建你的物質和心理安全感。", "Step inside the warmth and rebuild steadily.")
        ),
        MinorSeed(
            suit: .pentacles, number: 6, polarity: .yes,
            upKW: (["善意流转", "施受平衡", "贵人扶持"], ["善意流轉", "施受平衡", "貴人扶持"], ["Generosity", "Reciprocity", "Fair Support"]),
            revKW: (["付出失衡", "附带条件", "讨好透支"], ["付出失衡", "附帶條件", "討好透支"], ["Unequal Exchange", "Strings Attached", "Overgiving"]),
            upCore: ("一手拿着秤，一手送出帮助。资源、善意和贵人的支持，正在公平地流动。", "一手拿著秤，一手送出幫助。資源、善意和貴人的支持，正在公平地流動。", "Balanced generosity and mentorship circulate prosperity fairly in both directions."),
            revCore: ("检视关系或合作中的付出是不是太偏了，避免带着委屈的单方面讨好。", "檢視關係或合作中的付出是不是太偏了，避免帶著委屈的單方面討好。", "Watch for lopsided favors or unspoken strings attached."),
            upAdvice: ("有余力时慷慨助人，需要时也坦然接受善意。", "有餘力時慷慨助人，需要時也坦然接受善意。", "Give and receive support with equal grace."),
            revAdvice: ("让善意回归健康对等，先照顾好自身的平衡。", "讓善意回歸健康對等，先照顧好自身的平衡。", "Restore fair boundaries around time, money, and energy.")
        ),
        MinorSeed(
            suit: .pentacles, number: 7, polarity: .yes,
            upKW: (["耕耘静候", "阶段复盘", "长期回报"], ["耕耘靜候", "階段復盤", "長期回報"], ["Patient Harvest", "Assessment", "Long-Term Growth"]),
            revKW: (["急于求成", "怀疑投入", "调整耕作"], ["急於求成", "懷疑投入", "調整耕作"], ["Impatience", "Diminishing Returns", "Pruning"]),
            upCore: ("你的付出正慢慢结出果实。停下来看看进度，耐心会有回报。", "你的付出正慢慢結出果實。停下來看看進度，耐心會有回報。", "Your effort is slowly bearing fruit. Pause to review progress. Patience will pay off."),
            revCore: ("你太急着看结果，或怀疑自己的努力。先检查哪里需要调整，别轻易放弃。", "你太急著看結果，或懷疑自己的努力。先檢查哪裡需要調整，別輕易放棄。", "You're rushing for results or doubting your effort. Check what needs adjusting, and don't give up too quickly."),
            upAdvice: ("做一次阶段性的检讨，然后继续走下去。", "做一次階段性的檢討，然後繼續走下去。", "Do a progress review and keep going."),
            revAdvice: ("调整做法，把时间用在最有效的地方。", "調整做法，把時間用在最有效的地方。", "Adjust your approach and put your time where it works best.")
        ),
        MinorSeed(
            suit: .pentacles, number: 8, polarity: .yes,
            upKW: (["专注匠心", "刻意练习", "精益求精"], ["專注匠心", "刻意練習", "精益求精"], ["Diligent Craft", "Skill Mastery", "Focus"]),
            revKW: (["机械重复", "完美主义卡壳", "敷衍倦怠"], ["機械重複", "完美主義卡殼", "敷衍倦怠"], ["Tedium", "Perfectionism", "Burned-Out Routine"]),
            upCore: ("你专心地练习，一点一点把手艺做好。这种踏实的努力会累积出实力。", "你專心地練習，一點一點把手藝做好。這種踏實的努力會累積出實力。", "You're practicing with focus and improving bit by bit. Steady effort builds real skill."),
            revCore: ("做事变得机械，没什么心思；或是怕做不好，一直不敢交出成果。", "做事變得機械，沒什麼心思；或是怕做不好，一直不敢交出成果。", "Your work has gone mechanical, or you're afraid to finish and share it. Both are worth noticing."),
            upAdvice: ("专心做好眼前这件事，练习久了，自然就熟练了。", "專心做好眼前這件事，練習久了，自然就熟練了。", "Focus on this one task. Practice makes it natural."),
            revAdvice: ("换个方法学习，做完就交出去，不必一直修改。", "換個方法學習，做完就交出去，不必一直修改。", "Try a new way to learn, and finish and share the work instead of endlessly revising it.")
        ),
        MinorSeed(
            suit: .pentacles, number: 9, polarity: .yes,
            upKW: (["独立自主", "丰裕自在", "自我成就"], ["獨立自主", "豐裕自在", "自我成就"], ["Self-Sufficiency", "Refined Abundance", "Grace"]),
            revKW: (["工作狂透支", "依赖隐忧", "虚荣消费"], ["工作狂透支", "依賴隱憂", "虛榮消費"], ["Overwork", "Hollow Luxury", "Independence Check"]),
            upCore: ("你靠自己的努力过上了舒服的生活，经济独立，也能好好享受这份从容。", "你靠自己的努力過上了舒服的生活，經濟獨立，也能好好享受這份從容。", "Your own effort has given you a comfortable life. Enjoy this ease."),
            revCore: ("成果不少，却一直忙个不停，忘了休息。或是花钱太在意别人的眼光。", "成果不少，卻一直忙個不停，忘了休息。或是花錢太在意別人的眼光。", "You have results but keep working nonstop and forget to rest. Or you may be spending to impress others."),
            upAdvice: ("奖励自己一下，享受独处和自在的时间。", "獎勵自己一下，享受獨處和自在的時間。", "Reward yourself and enjoy some quiet, free time."),
            revAdvice: ("花钱前先想想，是为了自己需要，还是为了别人的眼光。", "花錢前先想想，是為了自己需要，還是為了別人的眼光。", "Before you spend, ask whether it's for your own needs or for other people's eyes.")
        ),
        MinorSeed(
            suit: .pentacles, number: 10, polarity: .yes,
            upKW: (["家业稳固", "长久富足", "传承"], ["家業穩固", "長久富足", "傳承"], ["Lasting Stability", "Long-Term Wealth", "Legacy"]),
            revKW: (["家里有摩擦", "只看短期", "重新整理财务"], ["家裡有摩擦", "只看短期", "重新整理財務"], ["Family Friction", "Short-Term Focus", "Rebuilding Finances"]),
            upCore: ("你的根基稳，家庭或事业都有长期的保障，适合为未来做打算。", "你的根基穩，家庭或事業都有長期的保障，適合為未來做打算。", "Your base is solid, with long-term security in family or work. Good time to plan for the future."),
            revCore: ("家人或合伙人在钱的事上有分歧，或者有人只看眼前利益。坦白对齐一下。", "家人或合夥人在錢的事上有分歧，或者有人只看眼前利益。坦白對齊一下。", "Family or partners may disagree about money, or someone is focused only on short-term gains. Talk openly."),
            upAdvice: ("用长远的眼光做决定，给下一代留下稳定的基础。", "用長遠的眼光做決定，給下一代留下穩定的基礎。", "Make choices with a long view and build something stable for the future."),
            revAdvice: ("和身边人讲清楚财务安排，一起守住共同的基本盘。", "和身邊人講清楚財務安排，一起守住共同的基本盤。", "Be clear with the people involved about finances and protect your shared base together.")
        ),
        MinorSeed(
            suit: .pentacles, number: 11, polarity: .yes,
            upKW: (["踏实求学", "专注新技", "务实起步"], ["踏實求學", "專注新技", "務實起步"], ["Studious Growth", "Practical Plan", "Apprenticeship"]),
            revKW: (["拖延分心", "纸上谈兵", "缺乏落地"], ["拖延分心", "紙上談兵", "缺乏落地"], ["Procrastination", "Unfocused", "Stalled Plan"]),
            upCore: ("你认真地学东西，或开始一个实际的计划。踏踏实实地学，会有收获。", "你認真地學東西，或開始一個實際的計畫。踏踏實實地學，會有收穫。", "Earnest study and practical planning lay reliable bricks for future success."),
            revCore: ("资料收集了很多，却迟迟没有动手。用每天三十分钟的小行动，打破拖延。", "資料收集了很多，卻遲遲沒有動手。用每天三十分鐘的小行動，打破拖延。", "Turn passive study into daily hands-on execution."),
            upAdvice: ("保持谦逊好学，把新知识立刻用到实际的小事中。", "保持謙遜好學，把新知識立刻用到實際的小事中。", "Learn methodically and build tangible proof of work."),
            revAdvice: ("放下完美准备的执念，今天就开始第一课。", "放下完美準備的執念，今天就開始第一課。", "Start small today rather than over-preparing forever.")
        ),
        MinorSeed(
            suit: .pentacles, number: 12, polarity: .yes,
            upKW: (["稳扎稳打", "信守承诺", "日拱一卒"], ["穩紮穩打", "信守承諾", "日拱一卒"], ["Steady Reliability", "Persistence", "Follow-Through"]),
            revKW: (["墨守成规", "节奏沉闷", "固执停滞"], ["墨守成規", "節奏沈悶", "固執停滯"], ["Stuck in Rut", "Stubbornness", "Zero Risk"]),
            upCore: ("你不追求快，但每一步都踩在稳当的地方。靠谱和持续，终会带你走到终点。", "你不追求快，但每一步都踩在穩當的地方。靠譜和持續，終會帶你走到終點。", "Unwavering consistency and dependable routines carry complex goals across the line."),
            revCore: ("稳健如果变成拒绝一切变化的死板习惯，就会错过优化和提效的机会。", "穩健如果變成拒絕一切變化的死板習慣，就會錯過優化和提效的機會。", "Refresh overly rigid routines with a breath of innovation."),
            upAdvice: ("相信日拱一卒的力量，做一个最值得信赖的长期主义者。", "相信日拱一卒的力量，做一個最值得信賴的長期主義者。", "Keep showing up steadily. Consistency wins the marathon."),
            revAdvice: ("在稳定的节奏里加入一点新方法，打破枯燥感。", "在穩定的節奏裡加入一點新方法，打破枯燥感。", "Loosen stubborn habits to welcome smarter tools.")
        ),
        MinorSeed(
            suit: .pentacles, number: 13, polarity: .yes,
            upKW: (["温暖丰饶", "务实关怀", "从容持家"], ["溫暖豐饒", "務實關懷", "從容持家"], ["Grounded Nurture", "Practical Abundance", "Hospitality"]),
            revKW: (["操劳过度", "安全感焦虑", "忽视自我"], ["操勞過度", "安全感焦慮", "忽視自我"], ["Self-Neglect", "Material Worry", "Overburdened Care"]),
            upCore: ("你既温暖又务实，把工作和生活都打理得井井有条，身边的人也因此安心。", "你既溫暖又務實，把工作和生活都打理得井井有條，身邊的人也因此安心。", "Warm, down-to-earth wisdom creates a thriving home, body, and livelihood."),
            revCore: ("你替所有人操心吃住和日常琐事，记得停下来，也好好照顾一下自己。", "你替所有人操心吃住和日常瑣事，記得停下來，也好好照顧一下自己。", "Stop putting yourself last on the care list. Tend your own comfort."),
            upAdvice: ("吃好睡好，把身边的空间打理好，踏实的生活最养人。", "吃好睡好，把身邊的空間打理好，踏實的生活最養人。", "Ground yourself through nourishing routines and practical care."),
            revAdvice: ("放下多余的物质担忧，把一半的温柔留给自己。", "放下多餘的物質擔憂，把一半的溫柔留給自己。", "Rebalance caregiving with restorative self-tenderness.")
        ),
        MinorSeed(
            suit: .pentacles, number: 14, polarity: .yes,
            upKW: (["丰盛掌舵", "稳健经营", "厚重格局"], ["豐盛掌舵", "穩健經營", "厚重格局"], ["Abundant Stewardship", "Enterprise", "Trusted Pillar"]),
            revKW: (["唯利是图", "固执保守", "物质焦虑"], ["唯利是圖", "固執保守", "物質焦慮"], ["Material Rigidity", "Control", "Stubborn Conservatism"]),
            upCore: ("你是沉稳的实干家，很会经营资源，也能为自己和身边的人撑起可靠的依靠。", "你是沈穩的實幹家，很會經營資源，也能為自己和身邊的人撐起可靠的依靠。", "Seasoned stewardship turns patient enterprise into generous, rock-solid prosperity."),
            revCore: ("别让账面数字决定生活的全部意义，守成之余，也要保持一点豁达。", "別讓帳面數字決定生活的全部意義，守成之餘，也要保持一點豁達。", "Measure wealth by quality of life and generosity, not rigid control alone."),
            upAdvice: ("用长期稳健的做法经营资源，也愿意和别人分享。", "用長期穩健的做法經營資源，也願意和別人分享。", "Steward your resources patiently and share abundance wisely."),
            revAdvice: ("松开对控制感的执念，真正的富足来自内心的踏实。", "鬆開對控制感的執念，真正的富足來自內心的踏實。", "Relax rigid control and trust the solid foundation beneath you.")
        ),
    ]
}
