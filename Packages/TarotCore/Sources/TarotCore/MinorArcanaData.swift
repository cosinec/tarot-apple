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

            let upDomains = expandDomains(
                suit: s.suit,
                isUpright: true,
                core: s.upCore,
                advice: s.upAdvice
            )
            let revDomains = expandDomains(
                suit: s.suit,
                isUpright: false,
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
                affirmation: buildAffirmation(suit: s.suit, upKeywords: s.upKW)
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

    private static func buildAffirmation(
        suit: TarotSuit,
        upKeywords: ([String], [String], [String])
    ) -> LocalizedText {
        let kwCN = upKeywords.0.first ?? "澄明"
        let kwTW = upKeywords.1.first ?? "澄明"
        let kwEN = (upKeywords.2.first ?? "Clarity").lowercased()
        switch suit {
        case .wands:
            return LocalizedText(
                zhCN: "我点燃内心的热忱，以「\(kwCN)」勇敢行动。",
                zhTW: "我點燃內心的熱忱，以「\(kwTW)」勇敢行動。",
                en: "I channel my inner fire into inspired \(kwEN)."
            )
        case .cups:
            return LocalizedText(
                zhCN: "我温柔敞开心扉，在「\(kwCN)」中感受流动的爱。",
                zhTW: "我溫柔敞開心扉，在「\(kwTW)」中感受流動的愛。",
                en: "I open my heart gently to flowing \(kwEN)."
            )
        case .swords:
            return LocalizedText(
                zhCN: "我保持思绪澄明，在「\(kwCN)」中照见真实方向。",
                zhTW: "我保持思緒澄明，在「\(kwTW)」中照見真實方向。",
                en: "My mind stays clear, calm, and anchored in \(kwEN)."
            )
        default:
            return LocalizedText(
                zhCN: "我脚踏实地耕耘，在「\(kwCN)」中收获稳固丰盛。",
                zhTW: "我腳踏實地耕耘，在「\(kwTW)」中收穫穩固豐盛。",
                en: "I cultivate grounded \(kwEN) step by patient step."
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
                zhCN: "\(core.0) 在感情中，热忱与坦率主动将点燃彼此的吸引力。",
                zhTW: "\(core.1) 在感情中，熱忱與坦率主動將點燃彼此的吸引力。",
                en: "\(core.2) In love, warm initiative and authentic spark energize connection."
            )
            career = LocalizedText(
                zhCN: "职场行动力与创造欲旺盛，适合果断推进关键目标并展现担当。",
                zhTW: "職場行動力與創造欲旺盛，適合果斷推進關鍵目標並展現擔當。",
                en: "High creative drive propels projects forward with visible leadership."
            )
            wealth = LocalizedText(
                zhCN: "积极开拓主业或新副业渠道，行动力正在转化为实质增长。",
                zhTW: "積極開拓主業或新副業渠道，行動力正在轉化為實質增長。",
                en: "Proactive enterprise opens fresh income momentum."
            )
        case (.wands, false):
            love = LocalizedText(
                zhCN: "\(core.0) 感情里宜放缓急躁情绪，多给彼此一点耐心与呼吸空间。",
                zhTW: "\(core.1) 感情裡宜放緩急躁情緒，多給彼此一點耐心與呼吸空間。",
                en: "\(core.2) In relationships, soften impatience and listen before reacting."
            )
            career = LocalizedText(
                zhCN: "检视精力是否分散或节奏过载，先稳住核心优先级再发力。",
                zhTW: "檢視精力是否分散或節奏過載，先穩住核心優先級再發力。",
                en: "Trim scattered commitments and pace your energy sustainably."
            )
            wealth = LocalizedText(
                zhCN: "避免一时兴起的冲动投入，稳健核实回报周期。",
                zhTW: "避免一時興起的衝動投入，穩健核實回報週期。",
                en: "Hold off impulsive expenditures until timing stabilizes."
            )
        case (.cups, true):
            love = LocalizedText(
                zhCN: "\(core.0) 温柔共情与心意流动让亲密关系格外细腻滋养。",
                zhTW: "\(core.1) 溫柔共情與心意流動讓親密關係格外細膩滋養。",
                en: "\(core.2) Emotional warmth and sincere empathy deepen tender closeness."
            )
            career = LocalizedText(
                zhCN: "人际协作融洽，直觉审美与同理心会帮你在团队中赢得信任。",
                zhTW: "人際協作融洽，直覺審美與同理心會幫你在團隊中贏得信任。",
                en: "Harmonious teamwork and intuitive creativity elevate your craft."
            )
            wealth = LocalizedText(
                zhCN: "顺应心意与良性人脉合作，物质与精神满足感同步回升。",
                zhTW: "順應心意與良性人脈合作，物質與精神滿足感同步回升。",
                en: "Supportive relationships and aligned work nurture steady prosperity."
            )
        case (.cups, false):
            love = LocalizedText(
                zhCN: "\(core.0) 先温柔安顿好自己的情绪边界，别让敏感猜疑消耗爱意。",
                zhTW: "\(core.1) 先溫柔安頓好自己的情緒邊界，別讓敏感猜疑消耗愛意。",
                en: "\(core.2) Tend to your own emotional cup first before reading into silence."
            )
            career = LocalizedText(
                zhCN: "抽离职场情绪干扰，用客观边界保护自己的专注与热情。",
                zhTW: "抽離職場情緒干擾，用客觀邊界保護自己的專注與熱情。",
                en: "Set healthy emotional boundaries to restore workplace clarity."
            )
            wealth = LocalizedText(
                zhCN: "区分情绪化安慰消费与真实需求，保持理性账本。",
                zhTW: "區分情緒化安慰消費與真實需求，保持理性帳本。",
                en: "Avoid mood-driven spending; separate feelings from financial choices."
            )
        case (.swords, true):
            love = LocalizedText(
                zhCN: "\(core.0) 坦诚清晰的对话能拨开迷雾，建立清醒而尊重的连接。",
                zhTW: "\(core.1) 坦誠清晰的對話能撥開迷霧，建立清醒而尊重的連接。",
                en: "\(core.2) Clear, honest dialogue cuts through confusion and builds respect."
            )
            career = LocalizedText(
                zhCN: "逻辑剖析与决策判断力敏锐，适合攻克复杂问题与厘清策略。",
                zhTW: "邏輯剖析與決策判斷力敏銳，適合攻克複雜問題與釐清策略。",
                en: "Sharp analytical thinking resolves complex problems decisively."
            )
            wealth = LocalizedText(
                zhCN: "依靠冷静数据与条理分析把控风险，止损与配置干净利落。",
                zhTW: "依靠冷靜數據與條理分析把控風險，止損與配置乾淨利落。",
                en: "Objective analysis and clear rules safeguard financial decisions."
            )
        case (.swords, false):
            love = LocalizedText(
                zhCN: "\(core.0) 放下锋利的言辞与过度脑补，温柔沟通更能触达真心。",
                zhTW: "\(core.1) 放下鋒利的言辭與過度腦補，溫柔溝通更能觸達真心。",
                en: "\(core.2) Soften sharp words and release anxious overthinking in love."
            )
            career = LocalizedText(
                zhCN: "走出思绪内耗与反复纠结，把复杂顾虑落到具体小步验证。",
                zhTW: "走出思緒內耗與反覆糾結，把複雜顧慮落到具體小步驗證。",
                en: "Step out of mental loops by testing one small concrete action."
            )
            wealth = LocalizedText(
                zhCN: "切忌在焦虑或信息过载时仓促操作，先静心复核条款。",
                zhTW: "切忌在焦慮或資訊過載時倉促操作，先靜心覆核條款。",
                en: "Pause hasty financial moves when experiencing mental fatigue."
            )
        case (_, true):
            love = LocalizedText(
                zhCN: "\(core.0) 细水长流的陪伴与具体行动承诺，让安全感日益深厚。",
                zhTW: "\(core.1) 細水長流的陪伴與具體行動承諾，讓安全感日益深厚。",
                en: "\(core.2) Steadfast presence and tangible care cultivate lasting trust."
            )
            career = LocalizedText(
                zhCN: "扎实打磨专业基本功与交付品质，时间正在为你兑现复利价值。",
                zhTW: "紮實打磨專業基本功與交付品質，時間正在為你兌現複利價值。",
                en: "Diligent craftsmanship and reliable execution build compounding rewards."
            )
            wealth = LocalizedText(
                zhCN: "财务根基稳健向好，适合储蓄规划、技能投资与长期复利积累。",
                zhTW: "財務根基穩健向好，適合儲蓄規劃、技能投資與長期複利積累。",
                en: "Practical stewardship strengthens assets and long-term abundance."
            )
        default:
            love = LocalizedText(
                zhCN: "\(core.0) 别让现实琐事遮住温情，重新平衡生活投入与情感关怀。",
                zhTW: "\(core.1) 別讓現實瑣事遮住溫情，重新平衡生活投入與情感關懷。",
                en: "\(core.2) Don't let material stress crowd out simple everyday warmth."
            )
            career = LocalizedText(
                zhCN: "审视投入产出效率，跳出低效重复劳动，升级核心方法。",
                zhTW: "審視投入產出效率，跳出低效重複勞動，升級核心方法。",
                en: "Reassess resource allocation and refine inefficient workflows."
            )
            wealth = LocalizedText(
                zhCN: "稳固现金流安全边际，查漏补缺，避免短视透支。",
                zhTW: "穩固現金流安全邊際，查漏補缺，避免短視透支。",
                en: "Tighten budget leaks and prioritize resilient cash reserves."
            )
        }

        return CardDimensionMeaning(
            summary: LocalizedText(zhCN: core.0, zhTW: core.1, en: core.2),
            love: love,
            career: career,
            wealth: wealth,
            advice: LocalizedText(zhCN: advice.0, zhTW: advice.1, en: advice.2)
        )
    }

    private static let allSeeds: [MinorSeed] = wandsSeeds + cupsSeeds + swordsSeeds + pentaclesSeeds

    // MARK: - 14 Wands (Fire)
    private static let wandsSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .wands, number: 1, polarity: .yes,
            upKW: (["灵感火花", "全新行动", "热忱迸发"], ["靈感火花", "全新行動", "熱忱迸發"], ["Creative Spark", "Bold Start", "Inspiration"]),
            revKW: (["起步迟疑", "动力受阻", "灵感未熟"], ["起步遲疑", "動力受阻", "靈感未熟"], ["Delayed Spark", "Hesitation", "Low Fuel"]),
            upCore: ("一束纯粹的创造火种落在手中，新想法与行动力正蠢蠢欲动。", "一束純粹的創造火種落在手中，新想法與行動力正蠢蠢欲動。", "A pure torch of inspiration ignites fresh passion and bold beginnings."),
            revCore: ("心中已有火苗却迟迟未找到助燃口，先清理阻碍行动的顾虑。", "心中已有火苗卻遲遲未找到助燃口，先清理阻礙行動的顧慮。", "A promising spark waits for clearer direction before catching flame."),
            upAdvice: ("趁热打铁迈出第一步，热情是最好的燃料。", "趁熱打鐵邁出第一步，熱情是最好的燃料。", "Seize the spark now while enthusiasm runs high."),
            revAdvice: ("先蓄养能量、聚焦切入点再点火起跑。", "先蓄養能量、聚焦切入點再點火起跑。", "Refine your ignition point before launching.")
        ),
        MinorSeed(
            suit: .wands, number: 2, polarity: .yes,
            upKW: (["远景规划", "眺望版图", "统筹布局"], ["遠景規劃", "眺望版圖", "統籌佈局"], ["Future Planning", "Broader Horizons", "Vision"]),
            revKW: (["安于舒适区", "计划犹豫", "畏惧未知"], ["安於舒適區", "計畫猶豫", "畏懼未知"], ["Playing Small", "Indecision", "Fear of Unknown"]),
            upCore: ("站在城垛远眺世界，你已准备好跳出舒适区规划更辽阔的版图。", "站在城垛遠眺世界，你已準備好跳出舒適區規劃更遼闊的版圖。", "Standing atop your battlements, map out a bolder horizon beyond comfort."),
            revCore: ("在熟悉安全区与未知远方之间摇摆，缺乏落地的路线图。", "在熟悉安全區與未知遠方之間搖擺，缺乏落地的路線圖。", "Staying inside familiar walls limits growth—sketch a concrete plan."),
            upAdvice: ("将宏大愿景拆解成可执行的远征路线。", "將宏大願景拆解成可執行的遠征路線。", "Turn distant vision into a clear action roadmap."),
            revAdvice: ("缩小未知的恐惧，先做一次低成本试水。", "縮小未知的恐懼，先做一次低成本試水。", "Test new territory with one manageable step.")
        ),
        MinorSeed(
            suit: .wands, number: 3, polarity: .yes,
            upKW: (["扬帆远航", "视野扩张", "初见回响"], ["揚帆遠航", "視野擴張", "初見迴響"], ["Expansion", "Foresight", "Ships Coming In"]),
            revKW: (["推进延误", "视野受限", "协同受阻"], ["推進延誤", "視野受限", "協同受阻"], ["Delays", "Narrow Scope", "Headwinds"]),
            upCore: ("先前的播种已化作远航船队，跨界合作与更大舞台正传来积极回音。", "先前的播種已化作遠航船隊，跨界合作與更大舞台正傳來積極回音。", "Your vessels have set sail; expansion and early returns appear on the horizon."),
            revCore: ("外部反馈比预期稍慢一步，需要检查衔接环节并保持战略耐心。", "外部回饋比預期稍慢一步，需要檢查銜接環節並保持戰略耐心。", "Minor logistical headwinds call for flexible route adjustments."),
            upAdvice: ("放眼长远与外部世界连接，大胆拓展边界。", "放眼長遠與外部世界連接，大膽拓展邊界。", "Look outward and welcome wider collaboration."),
            revAdvice: ("复盘计划盲区，稳住节奏静候船队靠岸。", "復盤計畫盲區，穩住節奏靜候船隊靠岸。", "Adjust course calmly while awaiting delayed results.")
        ),
        MinorSeed(
            suit: .wands, number: 4, polarity: .yes,
            upKW: (["欢庆丰收", "稳固归属", "阶段圆满"], ["歡慶豐收", "穩固歸屬", "階段圓滿"], ["Celebration", "Homecoming", "Milestone Joy"]),
            revKW: (["短暂波折", "仪式缺失", "归属波动"], ["短暫波折", "儀式缺失", "歸屬波動"], ["Muted Celebration", "Transition", "Domestic Friction"]),
            upCore: ("花环高悬的温暖庆典，阶段性努力迎来值得欢呼的安定与喜悦。", "花環高懸的溫暖慶典，階段性努力迎來值得歡呼的安定與喜悅。", "Garlands of celebration mark a joyful milestone and warm belonging."),
            revCore: ("忙碌让你忽略了为已取得的进展庆贺，或生活环境正经历小过渡。", "忙碌讓你忽略了為已取得的進展慶賀，或生活環境正經歷小過渡。", "Pause amidst transition to honor the stability you have already built."),
            upAdvice: ("与珍视的人共同分享这份稳稳的喜悦。", "與珍視的人共同分享這份穩穩的喜悅。", "Pause to celebrate milestones with those who matter."),
            revAdvice: ("主动创造一点生活仪式感，重温内心安稳。", "主動創造一點生活儀式感，重溫內心安穩。", "Create a small moment of warmth and gratitude today.")
        ),
        MinorSeed(
            suit: .wands, number: 5, polarity: .no,
            upKW: (["良性交锋", "观点碰撞", "磨合竞争"], ["良性交鋒", "觀點碰撞", "磨合競爭"], ["Competition", "Creative Friction", "Debate"]),
            revKW: (["平息纷争", "回避冲突", "消耗内斗"], ["平息紛爭", "迴避衝突", "消耗內鬥"], ["Avoiding Conflict", "Resolving Tension", "Truce"]),
            upCore: ("多元声音激烈碰撞，虽有嘈杂切磋，却能激发出更强实力。", "多元聲音激烈碰撞，雖有嘈雜切磋，卻能激發出更強實力。", "Spirited competition and clashing viewpoints sharpen everyone's edge."),
            revCore: ("无谓的争执正在平息，或是你选择跳出低水平消耗专注自身赛道。", "無謂的爭執正在平息，或是你選擇跳出低水平消耗專注自身賽道。", "Step out of noisy ego battles or mediate a constructive truce."),
            upAdvice: ("把竞争当作切磋试炼场，在碰撞中提炼共识。", "把競爭當作切磋試煉場，在碰撞中提煉共識。", "Channel friction into healthy sportsmanship and growth."),
            revAdvice: ("无需每场争论都奉陪，把精力留给真正重要的事。", "無需每場爭論都奉陪，把精力留給真正重要的事。", "Conserve fire by walking away from unproductive noise.")
        ),
        MinorSeed(
            suit: .wands, number: 6, polarity: .yes,
            upKW: (["荣耀凯旋", "众人认可", "自信昂扬"], ["榮耀凱旋", "眾人認可", "自信昂揚"], ["Public Recognition", "Triumph", "Confidence"]),
            revKW: (["低调沉淀", "在意评价", "骄傲警醒"], ["低調沉澱", "在意評價", "驕傲警醒"], ["Private Victory", "Ego Check", "Seeking Approval"]),
            upCore: ("桂冠加身、掌声响起，你的付出正赢得实至名归的认可与高光时刻。", "桂冠加身、掌聲響起，你的付出正贏得實至名歸的認可與高光時刻。", "Laurel-crowned momentum brings well-earned recognition and morale."),
            revCore: ("不必把自我价值绑在外界掌声上，内在的笃定比聚光灯更持久。", "不必把自我價值綁在外界掌聲上，內在的篤定比聚光燈更持久。", "Anchor confidence internally rather than chasing external applause."),
            upAdvice: ("坦然接受赞誉，并带动身边伙伴一同前行。", "坦然接受讚譽，並帶動身邊夥伴一同前行。", "Own your achievement graciously and uplift your team."),
            revAdvice: ("肯定自己的默默进步，稳扎稳打自会发光。", "肯定自己的默默進步，穩紮穩打自會發光。", "Validate your own progress quietly and stay humble.")
        ),
        MinorSeed(
            suit: .wands, number: 7, polarity: .yes,
            upKW: (["坚守立场", "据理力争", "居高守势"], ["堅守立場", "據理力爭", "居高守勢"], ["Standing Ground", "Perseverance", "Conviction"]),
            revKW: (["防线疲惫", "过度防卫", "适时退让"], ["防線疲憊", "過度防衛", "適時退讓"], ["Overwhelmed", "Giving Ground", "Defensive Fatigue"]),
            upCore: ("你正站在优势高地迎接挑战，坚定守住原则与边界就能稳操胜券。", "你正站在優勢高地迎接挑戰，堅定守住原則與邊界就能穩操勝券。", "Hold your advantageous high ground with conviction despite pressure."),
            revCore: ("四面应付让你有些力不从心，分辨哪些阵地真正值得坚守。", "四面應付讓你有些力不從心，分辨哪些陣地真正值得堅守。", "Drop unnecessary battles so you can defend what truly counts."),
            upAdvice: ("相信自己的专业底气，不轻易因质疑退缩。", "相信自己的專業底氣，不輕易因質疑退縮。", "Stand firm on core principles; you hold the high ground."),
            revAdvice: ("放下无谓的处处设防，集中力量守好核心。", "放下無謂的處處設防，集中力量守好核心。", "Choose your battles selectively to replenish stamina.")
        ),
        MinorSeed(
            suit: .wands, number: 8, polarity: .yes,
            upKW: (["迅捷推进", "喜讯飞驰", "顺风加速"], ["迅捷推進", "喜訊飛馳", "順風加速"], ["Swift Momentum", "Rapid News", "Takeoff"]),
            revKW: (["节奏受阻", "仓促忙乱", "信息延迟"], ["節奏受阻", "倉促忙亂", "資訊延遲"], ["Slowdown", "Miscommunication", "Hasty Rush"]),
            upCore: ("停滞一扫而空，消息、旅行或关键进展正以破空之势飞速落地。", "停滯一掃而空，消息、旅行或關鍵進展正以破空之勢飛速落地。", "Arrows fly unobstructed—expect swift developments, news, and momentum."),
            revCore: ("欲速则不达，航班信息或沟通衔接易有小延迟，先稳住阵脚。", "欲速則不達，航班資訊或溝通銜接易有小延遲，先穩住陣腳。", "Frenzied haste causes mix-ups; slow down to align moving parts."),
            upAdvice: ("顺应高速节奏敏捷响应，果断接住好机会。", "順應高速節奏敏捷響應，果斷接住好機會。", "Move decisively with the wind at your back."),
            revAdvice: ("急事慢做，核对好沟通细节再发出指令。", "急事慢做，核對好溝通細節再發出指令。", "Double-check details instead of rushing blindly.")
        ),
        MinorSeed(
            suit: .wands, number: 9, polarity: .neutral,
            upKW: (["韧性守望", "黎明前夕", "百折不挠"], ["韌性守望", "黎明前夕", "百折不撓"], ["Grit", "Last Mile", "Resilient Guard"]),
            revKW: (["紧绷透支", "草木皆兵", "卸下防备"], ["緊繃透支", "草木皆兵", "卸下防備"], ["Exhaustion", "Paranoia", "Needing Rest"]),
            upCore: ("虽历经风雨略显疲惫，但你离终点仅一步之遥，过往经验正是你的铠甲。", "雖歷經風雨略顯疲憊，但你離終點僅一步之遙，過往經驗正是你的鎧甲。", "Battle-tested yet standing tall, summon one last reserve for the finish line."),
            revCore: ("长期紧绷的戒备正在透支体力，允许自己休整并寻求支援。", "長期緊繃的戒備正在透支體力，允許自己休整並尋求支援。", "Lower hyper-vigilant walls and rest before burnout sets in."),
            upAdvice: ("再坚持这最后一程，你比想象中更坚韧。", "再堅持這最後一程，你比想像中更堅韌。", "Hold steady through the final stretch; victory is near."),
            revAdvice: ("不必独自硬撑，先睡个好觉恢复元气。", "不必獨自硬撐，先睡個好覺恢復元氣。", "Share the load and allow genuine recuperation.")
        ),
        MinorSeed(
            suit: .wands, number: 10, polarity: .no,
            upKW: (["重担过载", "责任压肩", "亲力亲为"], ["重擔過載", "責任壓肩", "親力親為"], ["Heavy Burden", "Overcommitment", "Duty"]),
            revKW: (["学会减负", "委派分担", "放下包袱"], ["學會減負", "委派分擔", "放下包袱"], ["Delegation", "Releasing Load", "Lightening Up"]),
            upCore: ("你一个人抱起了十根沉重权杖，责任心虽强，却快遮住了看路的双眼。", "你一個人抱起了十根沉重權杖，責任心雖強，卻快遮住了看路的雙眼。", "Carrying every bundle alone obscures your view—success shouldn't crush joy."),
            revCore: ("你正明智地卸下不属于自己的包袱，学会授权与断舍离。", "你正明智地卸下不屬於自己的包袱，學會授權與斷捨離。", "You are wisely setting down excess obligations to breathe freely."),
            upAdvice: ("梳理清单，把非核心事务勇敢分担出去。", "梳理清單，把非核心事務勇敢分擔出去。", "Delegate and prune nonessential tasks immediately."),
            revAdvice: ("继续轻装简行，保留只属于你的核心使命。", "繼續輕裝簡行，保留只屬於你的核心使命。", "Keep streamlining until your pace feels sustainable.")
        ),
        MinorSeed(
            suit: .wands, number: 11, polarity: .yes,
            upKW: (["好奇探索", "振奋消息", "赤子热忱"], ["好奇探索", "振奮消息", "赤子熱忱"], ["Playful Discovery", "Good News", "Fresh Passion"]),
            revKW: (["三分钟热度", "方向游移", "急于表现"], ["三分鐘熱度", "方向游移", "急於表現"], ["Fickle Spark", "Half-Baked Idea", "Restlessness"]),
            upCore: ("令人振奋的新点子、新爱好或远方好消息正唤醒你纯粹的探索欲。", "令人振奮的新點子、新愛好或遠方好消息正喚醒你純粹的探索欲。", "Eager curiosity and upbeat news spark an adventurous new learning curve."),
            revCore: ("点子很多却容易三分钟热度，选定一个最心动的小目标深挖下去。", "點子很多卻容易三分鐘熱度，選定一個最心動的小目標深挖下去。", "Anchor scattered enthusiasm into one consistent experiment."),
            upAdvice: ("带着好奇心去尝试新事物，别怕显得青涩。", "帶著好奇心去嘗試新事物，別怕顯得青澀。", "Follow your curiosity boldly as an eager beginner."),
            revAdvice: ("给新热爱多一点持续投入的耐心。", "給新熱愛多一點持續投入的耐心。", "Commit past the initial novelty phase.")
        ),
        MinorSeed(
            suit: .wands, number: 12, polarity: .yes,
            upKW: (["无畏冲锋", "冒险热忱", "雷厉风行"], ["無畏衝鋒", "冒險熱忱", "雷厲風行"], ["Daring Action", "Adventure", "High Octane"]),
            revKW: (["鲁莽急躁", "半途转向", "脾气冲动"], ["魯莽急躁", "半途轉向", "脾氣衝動"], ["Impulsiveness", "Reckless Haste", "Frustration"]),
            upCore: ("骏马扬蹄疾驰，满腔热血与果敢行动力正带你冲破犹豫。", "駿馬揚蹄疾馳，滿腔熱血與果敢行動力正帶你衝破猶豫。", "Fearless momentum charges ahead; bold execution breaks stagnation."),
            revCore: ("冲得太急容易忽略路况，克制一时意气才能走得既快又稳。", "衝得太急容易忽略路況，克制一時意氣才能走得既快又穩。", "Temper fiery haste with foresight so energy isn't wasted."),
            upAdvice: ("勇敢出击，用行动点燃全场温度。", "勇敢出擊，用行動點燃全場溫度。", "Act courageously while keeping eyes on the horizon."),
            revAdvice: ("深呼吸三秒再出手，给热血配上一份沉着。", "深呼吸三秒再出手，給熱血配上一份沉著。", "Pair bold energy with a quick reality check.")
        ),
        MinorSeed(
            suit: .wands, number: 13, polarity: .yes,
            upKW: (["明媚自信", "温暖魅力", "独立创造"], ["明媚自信", "溫暖魅力", "獨立創造"], ["Magnetic Confidence", "Warmth", "Creative Grace"]),
            revKW: (["自信受挫", "情绪急躁", "过度比较"], ["自信受挫", "情緒急躁", "過度比較"], ["Shaken Confidence", "Jealousy", "Temper"]),
            upCore: ("向日葵般耀眼而温暖的生命力，你的真诚自信自然吸引同频的赞赏与好运。", "向日葵般耀眼而溫暖的生命力，你的真誠自信自然吸引同頻的讚賞與好運。", "Radiant like a sunflower, your warm authenticity magnetizes allies and success."),
            revCore: ("与他人比较暂时掩盖了你原本的光彩，找回属于自己的主场节奏。", "與他人比較暫時掩蓋了你原本的光彩，找回屬於自己的主場節奏。", "Stop comparing your flame to others—reclaim your natural warmth."),
            upAdvice: ("大方展现你的才华与热情，无需隐藏锋芒。", "大方展現你的才華與熱情，無需隱藏鋒芒。", "Shine unapologetically and inspire those around you."),
            revAdvice: ("停止内耗比较，重新为自己的独特之处鼓掌。", "停止內耗比較，重新為自己的獨特之處鼓掌。", "Replenish self-esteem before stepping back onstage.")
        ),
        MinorSeed(
            suit: .wands, number: 14, polarity: .yes,
            upKW: (["远见统帅", "格局感召", "果敢领航"], ["遠見統帥", "格局感召", "果敢領航"], ["Visionary Leadership", "Charisma", "Bold Strategy"]),
            revKW: (["专断急切", "眼高手低", "强势施压"], ["專斷急切", "眼高手低", "強勢施壓"], ["Overbearing", "Unrealistic", "Impatient Leader"]),
            upCore: ("兼具宏大愿景与感召力的领航者姿态，用格局与担当引领团队开疆拓土。", "兼具宏大願景與感召力的領航者姿態，用格局與擔當引領團隊開疆拓土。", "Command the big picture with inspiring vision and decisive entrepreneurship."),
            revCore: ("高标准若缺乏倾听容易变成施压，兼顾落地节奏更能凝聚人心。", "高標準若缺乏傾聽容易變成施壓，兼顧落地節奏更能凝聚人心。", "Lead through empowerment rather than domineering urgency."),
            upAdvice: ("站上更高格局拍板定调，以愿景感召同行者。", "站上更高格局拍板定調，以願景感召同行者。", "Step into visionary leadership and inspire bold execution."),
            revAdvice: ("多听一线反馈，让宏图稳稳落在实处。", "多聽一線回饋，讓宏圖穩穩落在實處。", "Ground grand visions with empathetic listening.")
        ),
    ]

    // MARK: - 14 Cups (Water)
    private static let cupsSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .cups, number: 1, polarity: .yes,
            upKW: (["爱意满溢", "心灵开启", "温柔新篇"], ["愛意滿溢", "心靈開啟", "溫柔新篇"], ["Overflowing Love", "Emotional Renewal", "Open Heart"]),
            revKW: (["情感压抑", "心门紧闭", "自我亏欠"], ["情感壓抑", "心門緊閉", "自我虧欠"], ["Emotional Block", "Empty Cup", "Guarded Heart"]),
            upCore: ("圣杯涌出清澈甘泉，真挚的心动、疗愈与直觉喜悦正温柔注满心间。", "聖杯湧出清澈甘泉，真摯的心動、療癒與直覺喜悅正溫柔注滿心間。", "A sacred chalice overflows with fresh affection, intuition, and emotional grace."),
            revCore: ("由于害怕受伤或长期疲惫，你的心门有些紧闭，请先温柔注满自己的杯子。", "由於害怕受傷或長期疲憊，你的心門有些緊閉，請先溫柔注滿自己的杯子。", "Refill your own emotional well before pouring out to others."),
            upAdvice: ("敞开心扉接纳善意与爱，让真实感受自然流淌。", "敞開心扉接納善意與愛，讓真實感受自然流淌。", "Receive love, inspiration, and tenderness wholeheartedly."),
            revAdvice: ("温柔拥抱自己的情绪，先做自己的避风港。", "溫柔擁抱自己的情緒，先做自己的避風港。", "Practice gentle self-compassion to reopen your heart.")
        ),
        MinorSeed(
            suit: .cups, number: 2, polarity: .yes,
            upKW: (["双向奔赴", "心意相通", "默契合作"], ["雙向奔赴", "心意相通", "默契合作"], ["Mutual Bond", "Soul Partnership", "Harmony"]),
            revKW: (["沟通错频", "付出失衡", "短暂疏离"], ["溝通錯頻", "付出失衡", "短暫疏離"], ["Misalignment", "Unbalanced Give", "Tension"]),
            upCore: ("两只圣杯平等相敬，真挚的情感共振或高度默契的伙伴关系正在凝结。", "兩隻聖杯平等相敬，真摯的情感共振或高度默契的夥伴關係正在凝結。", "Two chalices meet in equal respect, sealing heartfelt reciprocity and partnership."),
            revCore: ("彼此节奏暂时错位，坦诚说出心底期待即可消除无谓隔阂。", "彼此節奏暫時錯位，坦誠說出心底期待即可消除無謂隔閡。", "Bridge minor misunderstandings through honest, unguarded listening."),
            upAdvice: ("珍视平等互信的连接，主动表达欣赏与诚意。", "珍視平等互信的連接，主動表達欣賞與誠意。", "Nurture mutual respect and meet halfway."),
            revAdvice: ("先与自己和解，再用柔和语气对齐双方步调。", "先與自己和解，再用柔和語氣對齊雙方步調。", "Restore inner harmony before renegotiating connection.")
        ),
        MinorSeed(
            suit: .cups, number: 3, polarity: .yes,
            upKW: (["挚友欢聚", "同频喜悦", "社群共鸣"], ["摯友歡聚", "同頻喜悅", "社群共鳴"], ["Friendship", "Joyful Gathering", "Community"]),
            revKW: (["社交疲惫", "人际杂音", "需要独处"], ["社交疲憊", "人際雜音", "需要獨處"], ["Social Drain", "Gossip", "Solitude Needed"]),
            upCore: ("举杯同庆的温暖时刻，挚友支持、团队默契与轻松欢笑为你注入满满元气。", "舉杯同慶的溫暖時刻，摯友支持、團隊默契與輕鬆歡笑為你注入滿滿元氣。", "Raise a glass with kindred spirits—friendship and shared joy uplift your soul."),
            revCore: ("热闹应酬之后有些社交透支，远离八卦是非，回归简单纯粹的小圈子。", "熱鬧應酬之後有些社交透支，遠離八卦是非，回歸簡單純粹的小圈子。", "Step back from draining crowd dynamics to recharge quietly."),
            upAdvice: ("主动联络想念的朋友，在分享中放大快乐。", "主動聯絡想念的朋友，在分享中放大快樂。", "Celebrate life alongside supportive companions."),
            revAdvice: ("减少无效寒暄，把时间留给真正懂你的人。", "減少無效寒暄，把時間留給真正懂你的人。", "Protect your energy from superficial social noise.")
        ),
        MinorSeed(
            suit: .cups, number: 4, polarity: .neutral,
            upKW: (["意兴阑珊", "倦怠静思", "忽略契机"], ["意興闌珊", "倦怠靜思", "忽略契機"], ["Apathy", "Contemplation", "Missed Offer"]),
            revKW: (["重拾兴致", "走出沉闷", "看见新机"], ["重拾興致", "走出沉悶", "看見新機"], ["Reawakening", "Fresh Interest", "Stepping Out"]),
            upCore: ("盯着眼前的旧杯子发呆，可能会忽略云端正悄悄递来的那只新圣杯。", "盯著眼前的舊杯子發呆，可能會忽略雲端正悄悄遞來的那隻新聖杯。", "Fixating on boredom or mild dissatisfaction blinds you to a fresh gift nearby."),
            revCore: ("沉闷期正在结束，你重新抬起头，准备好接纳生活的新鲜邀请。", "沉悶期正在結束，你重新抬起頭，準備好接納生活的新鮮邀請。", "Stagnation lifts as curiosity and gratitude spark new engagement."),
            upAdvice: ("转换视角看看身边已被忽略的善意与新机会。", "轉換視角看看身邊已被忽略的善意與新機會。", "Look up—an overlooked opportunity sits right beside you."),
            revAdvice: ("趁兴致回暖主动走出去尝试一件新鲜小事。", "趁興致回暖主動走出去嘗試一件新鮮小事。", "Say yes to a refreshing change of scenery.")
        ),
        MinorSeed(
            suit: .cups, number: 5, polarity: .no,
            upKW: (["遗憾失落", "情绪释放", "身后尚存"], ["遺憾失落", "情緒釋放", "身後尚存"], ["Grief", "Regret", "Remaining Blessings"]),
            revKW: (["释怀疗愈", "转身向前", "重拾希望"], ["釋懷療癒", "轉身向前", "重拾希望"], ["Acceptance", "Moving Forward", "Healing"]),
            upCore: ("允许自己为洒掉的三只杯子难过，但别忘了转身——身后仍有两只盛满希望。", "允許自己為灑掉的三隻杯子難過，但別忘了轉身——身後仍有兩隻盛滿希望。", "Honor your grief over spilled cups, then turn toward the two still standing full."),
            revCore: ("悲伤的潮水渐渐退去，你正带着领悟原谅过往，迈上通往新生活的石桥。", "悲傷的潮水漸漸退去，你正帶著領悟原諒過往，邁上通往新生活的石橋。", "Heartache softens into wisdom as you turn toward remaining blessings."),
            upAdvice: ("温柔接纳遗憾，然后把目光投向依然留在身边的美好。", "溫柔接納遺憾，然後把目光投向依然留在身邊的美好。", "Acknowledge loss gently, then count what still stands."),
            revAdvice: ("走过那座桥，新的温暖正在前方等你。", "走過那座橋，新的溫暖正在前方等你。", "Cross the bridge into renewal with a lighter heart.")
        ),
        MinorSeed(
            suit: .cups, number: 6, polarity: .yes,
            upKW: (["纯真怀旧", "温暖初心", "故人善意"], ["純真懷舊", "溫暖初心", "故人善意"], ["Nostalgia", "Innocence", "Kindness"]),
            revKW: (["走出过去", "告别滤镜", "面向成长"], ["走出過去", "告別濾鏡", "面向成長"], ["Outgrowing Past", "Letting Go", "Present Focus"]),
            upCore: ("熟悉而纯粹的温暖记忆浮现，旧友联络、重拾童年热爱或无私善意带来慰藉。", "熟悉而純粹的溫暖記憶浮現，舊友聯絡、重拾童年熱愛或無私善意帶來慰藉。", "Sweet memories, old friends, and innocent generosity warm your present."),
            revCore: ("怀念虽美却不必困在回忆滤镜里，带着曾经的温暖大步走向成熟当下。", "懷念雖美卻不必困在回憶濾鏡裡，帶著曾經的溫暖大步走向成熟當下。", "Honor fond memories without living backward; embrace adult growth."),
            upAdvice: ("找回最初让你快乐的简单初心。", "找回最初讓你快樂的簡單初心。", "Reconnect with simple joys and sincere kindness."),
            revAdvice: ("感谢过去馈赠的养分，把重心放回今天与未来。", "感謝過去饋贈的養分，把重心放回今天與未來。", "Carry the warmth forward while living fully in today.")
        ),
        MinorSeed(
            suit: .cups, number: 7, polarity: .neutral,
            upKW: (["缤纷幻象", "选择众多", "辨别虚实"], ["繽紛幻象", "選擇眾多", "辨別虛實"], ["Daydreams", "Many Options", "Discernment"]),
            revKW: (["拨云见日", "务实聚焦", "果断取舍"], ["撥雲見日", "務實聚焦", "果斷取捨"], ["Clarity", "Grounded Choice", "Focus"]),
            upCore: ("云端浮现七种诱人愿景，想象力极其丰富，但需分清海市蜃楼与真实目标。", "雲端浮現七種誘人願景，想像力極其豐富，但需分清海市蜃樓與真實目標。", "Dazzling possibilities float in mist—distinguish soulful priorities from wishful mirages."),
            revCore: ("幻想泡沫散去，你已看清哪个选项真正可落地，决心变得清晰。", "幻想泡沫散去，你已看清哪個選項真正可落地，決心變得清晰。", "Illusions clear as you commit to one realistic, meaningful path."),
            upAdvice: ("先给选项做减法，选出唯一愿意脚踏实地投入的一项。", "先給選項做減法，選出唯一願意腳踏實地投入的一項。", "Filter dazzling options through practical reality."),
            revAdvice: ("锁定已选定的真实目标，立即着手落地。", "鎖定已選定的真實目標，立即著手落地。", "Trust your sober clarity and execute decisively.")
        ),
        MinorSeed(
            suit: .cups, number: 8, polarity: .neutral,
            upKW: (["追寻深意", "勇敢离开", "精神远行"], ["追尋深意", "勇敢離開", "精神遠行"], ["Walking Away", "Deeper Meaning", "Soul Quest"]),
            revKW: (["去留徘徊", "害怕改变", "重审现状"], ["去留徘徊", "害怕改變", "重審現狀"], ["Fear of Leaving", "Drifting", "Staying Put"]),
            upCore: ("表面虽看似不缺什么，但灵魂深处渴望更高意义，促使你转身走向远山。", "表面雖看似不缺什麼，但靈魂深處渴望更高意義，促使你轉身走向遠山。", "Outgrowing comfortable familiarity, you journey toward deeper spiritual truth."),
            revCore: ("在去与留之间反复拉扯，问问自己留下是因为热爱还是因为害怕未知。", "在去與留之間反覆拉扯，問問自己留下是因為熱愛還是因為害怕未知。", "Ask honestly whether staying serves growth or merely avoids discomfort."),
            upAdvice: ("忠于灵魂的召唤，告别不再滋养你的旧阶段。", "忠於靈魂的召喚，告別不再滋養你的舊階段。", "Have the courage to outgrow what no longer fulfills you."),
            revAdvice: ("厘清内心真正缺失的那一环再决定去留。", "釐清內心真正缺失的那一環再決定去留。", "Clarify what your heart seeks before making a move.")
        ),
        MinorSeed(
            suit: .cups, number: 9, polarity: .yes,
            upKW: (["心愿达成", "惬意满足", "感恩丰足"], ["心願達成", "愜意滿足", "感恩豐足"], ["Wish Fulfilled", "Contentment", "Gratitude"]),
            revKW: (["表象满足", "内心微缺", "调整期待"], ["表象滿足", "內心微缺", "調整期待"], ["Smugness", "Unmet Nuance", "Deeper Fulfillment"]),
            upCore: ("素有「美梦成真牌」之誉，内心的期盼正化作真切可感的愉悦与满足。", "素有「美夢成真牌」之譽，內心的期盼正化作真切可感的愉悅與滿足。", "The classic wish card—savor well-earned emotional satisfaction and comfort."),
            revCore: ("外在条件已算顺遂，若仍觉一丝空虚，不妨转向更深层的精神共鸣。", "外在條件已算順遂，若仍覺一絲空虛，不妨轉向更深層的精神共鳴。", "Look beyond surface indulgence toward authentic inner nourishment."),
            upAdvice: ("满怀感恩地享受当下的幸福与成果。", "滿懷感恩地享受當下的幸福與成果。", "Enjoy your blessings wholeheartedly and practice gratitude."),
            revAdvice: ("问问自己：除了外在达成，心灵真正渴望什么？", "問問自己：除了外在達成，心靈真正渴望什麼？", "Align outer wishes with deeper soulful values.")
        ),
        MinorSeed(
            suit: .cups, number: 10, polarity: .yes,
            upKW: (["彩虹圆满", "情感归宿", "和谐幸福"], ["彩虹圓滿", "情感歸宿", "和諧幸福"], ["Lasting Bliss", "Family Harmony", "Emotional Peace"]),
            revKW: (["关系磨合", "完美滤镜", "修复沟通"], ["關係磨合", "完美濾鏡", "修復溝通"], ["Strained Harmony", "Unspoken Tension", "Reconnecting"]),
            upCore: ("十杯映彩虹，温暖的归属感、亲密和谐与发自心底的安宁正环绕着你。", "十杯映彩虹，溫暖的歸屬感、親密和諧與發自心底的安寧正環繞著你。", "Under a rainbow of ten chalices, deep emotional peace and loving unity flourish."),
            revCore: ("不必强求童话般的完美表象，坦诚接纳彼此的不完美反而让关系更真实温暖。", "不必強求童話般的完美表象，坦誠接納彼此的不完美反而讓關係更真實溫暖。", "Drop picture-perfect expectations and nurture genuine everyday connection."),
            upAdvice: ("珍惜身边的温情羁绊，把爱意表达出来。", "珍惜身邊的溫情羈絆，把愛意表達出來。", "Cherish the loving bonds anchoring your life."),
            revAdvice: ("用一次真诚耐心的倾听修复细微隔阂。", "用一次真誠耐心的傾聽修復細微隔閡。", "Prioritize honest presence over surface appearances.")
        ),
        MinorSeed(
            suit: .cups, number: 11, polarity: .yes,
            upKW: (["温柔灵光", "浪漫讯息", "直觉萌芽"], ["溫柔靈光", "浪漫訊息", "直覺萌芽"], ["Sweet Message", "Creative Intuition", "Wonder"]),
            revKW: (["情绪化敏感", "玻璃心", "逃避现实"], ["情緒化敏感", "玻璃心", "逃避現實"], ["Moodiness", "Escapism", "Emotional Vulnerability"]),
            upCore: ("杯中跃出灵动小鱼，一句温柔问候、一缕艺术灵感或怦然心动悄然而至。", "杯中躍出靈動小魚，一句溫柔問候、一縷藝術靈感或怦然心動悄然而至。", "A gentle surprise, poetic message, or intuitive whisper delights your heart."),
            revCore: ("情绪容易因他人无心之语起伏，温柔接纳敏感的同时保持一点现实锚点。", "情緒容易因他人無心之語起伏，溫柔接納敏感的同時保持一點現實錨點。", "Ground tender feelings softly without retreating into daydreaming."),
            upAdvice: ("对直觉与温柔的小惊喜保持敞开好奇。", "對直覺與溫柔的小驚喜保持敞開好奇。", "Welcome serendipitous inspiration with an open heart."),
            revAdvice: ("安抚内在小孩，别把小情绪放大成否定。", "安撫內在小孩，別把小情緒放大成否定。", "Soothe sensitivity with creative expression and grounding.")
        ),
        MinorSeed(
            suit: .cups, number: 12, polarity: .yes,
            upKW: (["浪漫追寻", "诗意理想", "温柔邀约"], ["浪漫追尋", "詩意理想", "溫柔邀約"], ["Romantic Quest", "Chivalry", "Heart-Led"]),
            revKW: (["理想落差", "情绪多变", "空想迟疑"], ["理想落差", "情緒多變", "空想遲疑"], ["Unrealistic Ideal", "Mood Swings", "Vague Promises"]),
            upCore: ("手捧圣杯缓缓前行，浪漫邀约、艺术美感与跟随心意的温情举动正在发生。", "手捧聖杯緩緩前行，浪漫邀約、藝術美感與跟隨心意的溫情舉動正在發生。", "Guided by grace and imagination, heartfelt invitations and poetic ideals unfold."),
            revCore: ("过度美化想象容易在落地时产生落差，看清真实行动胜过动听承诺。", "過度美化想像容易在落地時產生落差，看清真實行動勝過動聽承諾。", "Balance romantic idealism with grounded follow-through."),
            upAdvice: ("让心意与美感引领行动，温柔表达善意。", "讓心意與美感引領行動，溫柔表達善意。", "Lead with sincere grace and imaginative warmth."),
            revAdvice: ("给浪漫加上一双落地的脚，兑现具体细节。", "給浪漫加上一雙落地的腳，兌現具體細節。", "Match poetic feelings with reliable daily actions.")
        ),
        MinorSeed(
            suit: .cups, number: 13, polarity: .yes,
            upKW: (["深邃共情", "温柔治愈", "澄明直觉"], ["深邃共情", "溫柔治癒", "澄明直覺"], ["Deep Empathy", "Intuitive Grace", "Emotional Wisdom"]),
            revKW: (["共情过载", "边界模糊", "情绪透支"], ["共情過載", "邊界模糊", "情緒透支"], ["Emotional Overload", "Poor Boundaries", "Martyrdom"]),
            upCore: ("如静海般深邃包容，你的共情力与直觉洞察能温柔抚平自己与他人的波澜。", "如靜海般深邃包容，你的共情力與直覺洞察能溫柔撫平自己與他人的波瀾。", "Calm oceanic compassion and psychic intuition bring profound healing."),
            revCore: ("吸收了太多外界情绪导致心力透支，请立刻建立温和而坚定的能量边界。", "吸收了太多外界情緒導致心力透支，請立刻建立溫和而堅定的能量邊界。", "Protect your empathetic heart from absorbing everyone else's storms."),
            upAdvice: ("信赖你的第一感觉，以温柔定力守护内心。", "信賴你的第一感覺，以溫柔定力守護內心。", "Listen deeply with compassion while honoring inner stillness."),
            revAdvice: ("照顾他人之前，先为自己的心灵留出清净海湾。", "照顧他人之前，先為自己的心靈留出清淨海灣。", "Set loving boundaries so your empathy stays replenished.")
        ),
        MinorSeed(
            suit: .cups, number: 14, polarity: .yes,
            upKW: (["沉稳包容", "情绪成熟", "睿智关怀"], ["沉穩包容", "情緒成熟", "睿智關懷"], ["Emotional Mastery", "Calm Counsel", "Diplomatic Care"]),
            revKW: (["压抑波澜", "冷热摇摆", "隐忍内耗"], ["壓抑波瀾", "冷熱搖擺", "隱忍內耗"], ["Suppressed Feelings", "Emotional Distance", "Moody Control"]),
            upCore: ("惊涛拍岸而宝座不动，兼具深厚情义与成熟定力，能稳稳托住复杂局面。", "驚濤拍岸而寶座不動，兼具深厚情義與成熟定力，能穩穩托住複雜局面。", "Seated steady amidst rolling seas, lead with mature empathy and composed wisdom."),
            revCore: ("习惯把情绪暗流压在平静表面下，找个安全出口坦诚倾诉会轻松许多。", "習慣把情緒暗流壓在平靜表面下，找個安全出口坦誠傾訴會輕鬆許多。", "Acknowledge hidden undertows honestly rather than bottling feelings up."),
            upAdvice: ("以宽厚平和的心态化解分歧，做情绪的主人。", "以寬厚平和的心態化解分歧，做情緒的主人。", "Respond to turbulence with compassionate composure."),
            revAdvice: ("成熟不是没有情绪，而是诚实看见并温柔疏导它。", "成熟不是沒有情緒，而是誠實看見並溫柔疏導它。", "Allow honest emotional expression instead of silent suppression.")
        ),
    ]

    // MARK: - 14 Swords (Air)
    private static let swordsSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .swords, number: 1, polarity: .yes,
            upKW: (["思想破晓", "真相洞见", "果断决断"], ["思想破曉", "真相洞見", "果斷決斷"], ["Mental Breakthrough", "Sharp Truth", "Clarity"]),
            revKW: (["思绪混沌", "言辞过激", "判断模糊"], ["思緒混沌", "言辭過激", "判斷模糊"], ["Clouded Logic", "Harsh Words", "Confusion"]),
            upCore: ("利剑划破迷雾直指苍穹，清晰的洞察力与果敢决断助你一剑破局。", "利劍劃破迷霧直指蒼穹，清晰的洞察力與果敢決斷助你一劍破局。", "A gleaming blade pierces confusion, delivering breakthrough clarity and truth."),
            revCore: ("信息杂乱导致思路一时打结，暂缓下结论，避免口舌争锋。", "資訊雜亂導致思路一時打結，暫緩下結論，避免口舌爭鋒。", "Step back until mental static clears before issuing sharp verdicts."),
            upAdvice: ("抓住核心逻辑，干净利落地做出正确决定。", "抓住核心邏輯，乾淨利落地做出正確決定。", "Cut straight to the essential truth and act clearly."),
            revAdvice: ("把纠缠的想法写下来梳理清楚再开口。", "把糾纏的想法寫下來梳理清楚再開口。", "Write down tangled thoughts to regain calm precision.")
        ),
        MinorSeed(
            suit: .swords, number: 2, polarity: .neutral,
            upKW: (["权衡僵持", "暂时休战", "蒙眼回避"], ["權衡僵持", "暫時休戰", "蒙眼迴避"], ["Stalemate", "Weighing Choices", "Guarded Truce"]),
            revKW: (["摘下眼罩", "打破僵局", "直面抉择"], ["摘下眼罩", "打破僵局", "直面抉擇"], ["Eyes Opened", "Decision Time", "Information Overload"]),
            upCore: ("双剑交叉于胸前，两难之际你选择暂时屏蔽干扰，但迟早需摘下眼罩看清现实。", "雙劍交叉於胸前，兩難之際你選擇暫時屏蔽干擾，但遲早需摘下眼罩看清現實。", "Blindfolded between two equal options, delaying the choice offers only temporary peace."),
            revCore: ("真相已经无法再回避，摘下眼罩面对现实，僵持反而随之松动。", "真相已經無法再迴避，摘下眼罩面對現實，僵持反而隨之鬆動。", "The blindfold comes off; facing facts breaks the stalemate."),
            upAdvice: ("收集缺失的关键事实，勇敢结合理性与直觉拍板。", "收集缺失的關鍵事實，勇敢結合理性與直覺拍板。", "Remove the blindfold, look at the facts, and choose."),
            revAdvice: ("既然已看清局势，就不必再犹豫拖延。", "既然已看清局勢，就不必再猶豫拖延。", "Move forward confidently now that the truth is visible.")
        ),
        MinorSeed(
            suit: .swords, number: 3, polarity: .no,
            upKW: (["刺痛清醒", "释放悲伤", "直面现实"], ["刺痛清醒", "釋放悲傷", "直面現實"], ["Heartache", "Honest Release", "Painful Truth"]),
            revKW: (["伤口愈合", "阴霾渐散", "自我宽恕"], ["傷口癒合", "陰霾漸散", "自我寬恕"], ["Emotional Recovery", "Forgiveness", "Silver Lining"]),
            upCore: ("雨水冲刷心头的刺痛，虽然真相有些扎心，但诚实哭出来正是排毒愈合的起点。", "雨水沖刷心頭的刺痛，雖然真相有些扎心，但誠實哭出來正是排毒癒合的起點。", "Sharp disappointment brings honest tears that cleanse deeper illusions."),
            revCore: ("最痛的时刻已经过去，拔出心头旧刺，乌云后正透出温柔修复的微光。", "最痛的時刻已經過去，拔出心頭舊刺，烏雲後正透出溫柔修復的微光。", "Sorrow recedes as gentle self-forgiveness mends past hurt."),
            upAdvice: ("别硬撑假装没事，温柔允许情绪自然流过并排空。", "別硬撐假裝沒事，溫柔允許情緒自然流過並排空。", "Let honest feelings release so true healing can begin."),
            revAdvice: ("停止反复翻看旧伤疤，轻装走向晴朗。", "停止反覆翻看舊傷疤，輕裝走向晴朗。", "Release lingering sorrow and welcome fresh air.")
        ),
        MinorSeed(
            suit: .swords, number: 4, polarity: .neutral,
            upKW: (["静养充电", "思维休眠", "暂缓出击"], ["靜養充電", "思維休眠", "暫緩出擊"], ["Rest", "Sanctuary", "Mental Recharge"]),
            revKW: (["复苏归来", "休息不足", "重返行动"], ["復甦歸來", "休息不足", "重返行動"], ["Re-entry", "Restlessness", "Burnout Warning"]),
            upCore: ("放下紧握的剑退入静谧圣堂，此刻最高效的策略就是彻底休息、恢复心神。", "放下緊握的劍退入靜謐聖堂，此刻最高效的策略就是徹底休息、恢復心神。", "Lay down your sword in quiet sanctuary; deep rest restores strategic clarity."),
            revCore: ("要么你已蓄满精力准备温和复出，要么身体正提醒你绝不能再透支硬扛。", "要麼你已蓄滿精力準備溫和復出，要麼身體正提醒你絕不能再透支硬扛。", "Ease gently back into motion—or heed urgent signals to rest."),
            upAdvice: ("给自己放个假，远离屏幕与焦虑，安心睡好。", "給自己放個假，遠離螢幕與焦慮，安心睡好。", "Prioritize stillness, sleep, and mental quiet today."),
            revAdvice: ("循序渐进恢复节奏，别一上来就满负荷运转。", "循序漸進恢復節奏，別一上來就滿負荷運轉。", "Return to activity at a measured, sustainable pace.")
        ),
        MinorSeed(
            suit: .swords, number: 5, polarity: .no,
            upKW: (["赢了争执输了情", "意气之争", "及时止战"], ["贏了爭執輸了情", "意氣之爭", "及時止戰"], ["Hollow Victory", "Ego Clash", "Pick Your Battles"]),
            revKW: (["握手言和", "放下执拗", "远离是非"], ["握手言和", "放下執拗", "遠離是非"], ["Reconciliation", "Moving On", "Dropping Pride"]),
            upCore: ("若为争一口气而伤了信任，哪怕赢了辩论也是空洞的胜利，三思哪些仗不必打。", "若為爭一口氣而傷了信任，哪怕贏了辯論也是空洞的勝利，三思哪些仗不必打。", "Winning an argument at the cost of trust leaves everyone poorer—choose peace over pride."),
            revCore: ("你已厌倦无意义的意气消耗，主动放下身段或抽身离开让你重获清爽。", "你已厭倦無意義的意氣消耗，主動放下身段或抽身離開讓你重獲清爽。", "Stepping away from bruised-ego drama restores dignity and calm."),
            upAdvice: ("问问自己：我是想解决问题，还是只想证明自己对？", "問問自己：我是想解決問題，還是只想證明自己對？", "Prioritize long-term harmony over winning the last word."),
            revAdvice: ("翻过旧争执这一页，把精力投向建设性的未来。", "翻過舊爭執這一頁，把精力投向建設性的未來。", "Make peace where possible and walk forward cleanly.")
        ),
        MinorSeed(
            suit: .swords, number: 6, polarity: .yes,
            upKW: (["渡往平静", "渐离风浪", "平稳过渡"], ["渡往平靜", "漸離風浪", "平穩過渡"], ["Calmer Waters", "Transition", "Gradual Healing"]),
            revKW: (["旧浪牵绊", "过渡缓慢", "带伤前行"], ["舊浪牽絆", "過渡緩慢", "帶傷前行"], ["Unfinished Baggage", "Rough Crossing", "Resistance"]),
            upCore: ("小舟正载着你驶离湍急风浪，虽带有一丝告别怅惘，前方已是平静水面。", "小舟正載著你駛離湍急風浪，雖帶有一絲告別悵惘，前方已是平靜水面。", "Your boat glides away from choppy turbulence toward calmer, kinder shores."),
            revCore: ("行囊里还装着舍不得丢的旧烦恼，减掉心理包袱船才能平稳靠岸。", "行囊裡還裝著捨不得丟的舊煩惱，減掉心理包袱船才能平穩靠岸。", "Lighten lingering emotional luggage to complete your transition smoothly."),
            upAdvice: ("相信你正在好转的路上，平稳过渡就是胜利。", "相信你正在好轉的路上，平穩過渡就是勝利。", "Trust the gentle crossing toward peaceful ground."),
            revAdvice: ("不必急着一步到位，允许自己慢慢卸下旧包袱。", "不必急著一步到位，允許自己慢慢卸下舊包袱。", "Release remaining anchors from the past one by one.")
        ),
        MinorSeed(
            suit: .swords, number: 7, polarity: .neutral,
            upKW: (["灵活智取", "独立策略", "留意隐情"], ["靈活智取", "獨立策略", "留意隱情"], ["Clever Strategy", "Discretion", "Hidden Move"]),
            revKW: (["坦诚面对", "冒名顶替感", "回归光明"], ["坦誠面對", "冒名頂替感", "回歸光明"], ["Coming Clean", "Imposter Syndrome", "Rethinking Tactics"]),
            upCore: ("硬碰硬不如巧借策略与独立行动，同时留意身边是否存在未挑明的小算盘。", "硬碰硬不如巧借策略與獨立行動，同時留意身邊是否存在未挑明的小算盤。", "Work smart and keep plans discreet, while staying alert to shortcuts or hidden agendas."),
            revCore: ("小聪明或回避终非长久之计，坦荡摆上台面反而能卸下心虚与压力。", "小聰明或迴避終非長久之計，坦蕩擺上檯面反而能卸下心虛與壓力。", "Drop convoluted workarounds and embrace transparent honesty."),
            upAdvice: ("运用巧劲与智慧破题，同时守住诚信底线。", "運用巧勁與智慧破題，同時守住誠信底線。", "Pair tactical agility with ethical integrity."),
            revAdvice: ("别怀疑自己的真才实学，坦率行动最省力。", "別懷疑自己的真才實學，坦率行動最省力。", "Trust transparent effort over clever shortcuts.")
        ),
        MinorSeed(
            suit: .swords, number: 8, polarity: .no,
            upKW: (["作茧自缚", "思维设限", "尚有出路"], ["作繭自縛", "思維設限", "尚有出路"], ["Self-Imposed Limits", "Feeling Trapped", "Mental Cage"]),
            revKW: (["解开束缚", "重获视角", "拿回主动"], ["解開束縛", "重獲視角", "拿回主動"], ["Mental Freedom", "New Agency", "Stepping Free"]),
            upCore: ("四周插着的宝剑并未真正封死去路，困住你双脚的更多是「我别无选择」的念头。", "四周插著的寶劍並未真正封死去路，困住你雙腳的更多是「我別無選擇」的念頭。", "The swords form an open ring—fearful beliefs bind you tighter than actual reality."),
            revCore: ("限制性信念正在松绑，当你摘下眼罩，会发现脚下其实处处可走。", "限制性信念正在鬆綁，當你摘下眼罩，會發現腳下其實處處可走。", "Limiting narratives dissolve as you reclaim personal agency."),
            upAdvice: ("换掉「我做不到」的叙事，先迈出一小步试试。", "換掉「我做不到」的敘事，先邁出一小步試試。", "Challenge fearful assumptions; you have more options than you see."),
            revAdvice: ("勇敢跨出旧思维围栏，自由就在眼前。", "勇敢跨出舊思維圍欄，自由就在眼前。", "Walk boldly out of old self-limiting stories.")
        ),
        MinorSeed(
            suit: .swords, number: 9, polarity: .no,
            upKW: (["深夜焦虑", "思虑过度", "放大担忧"], ["深夜焦慮", "思慮過度", "放大擔憂"], ["Nighttime Worry", "Overthinking", "Anxiety"]),
            revKW: (["走出梦魇", "倾诉释压", "曙光初现"], ["走出夢魘", "傾訴釋壓", "曙光初現"], ["Dawn After Worry", "Sharing Burdens", "Relief"]),
            upCore: ("深夜脑海预演的九成坏结果其实并不会发生，别让想象中的恐惧提前折磨自己。", "深夜腦海預演的九成壞結果其實並不會發生，別讓想像中的恐懼提前折磨自己。", "Midnight catastrophizing magnifies shadows far worse than daylight reality."),
            revCore: ("紧绷的焦虑正在松动，把心事说出来或摊在阳光下看，其实远没那么可怕。", "緊繃的焦慮正在鬆動，把心事說出來或攤在陽光下看，其實遠沒那麼可怕。", "Light breaks through anxious loops; sharing your worry halves its weight."),
            upAdvice: ("合上胡思乱想的开关，天亮后再按事实行动。", "合上胡思亂想的開關，天亮後再按事實行動。", "Breathe gently—reality is kinder than your 3 a.m. thoughts."),
            revAdvice: ("向值得信任的人倾诉，迎接清晨的轻松。", "向值得信任的人傾訴，迎接清晨的輕鬆。", "Step into daylight and let relief wash over you.")
        ),
        MinorSeed(
            suit: .swords, number: 10, polarity: .no,
            upKW: (["谷底翻篇", "彻底终结", "破晓在即"], ["谷底翻篇", "徹底終結", "破曉在即"], ["Rock Bottom Closure", "Finality", "Dawn Ahead"]),
            revKW: (["劫后复苏", "走出低谷", "重获新生"], ["劫後復甦", "走出低谷", "重獲新生"], ["Recovery", "Rising Again", "Resilience"]),
            upCore: ("最坏的消耗已经到此为止，远方海平线已泛起金色晨曦——此后每一步都是向上。", "最壞的消耗已經到此為止，遠方海平線已泛起金色晨曦——此後每一步都是向上。", "A draining chapter hits absolute completion; notice the golden sunrise already breaking."),
            revCore: ("你正从过往的疲惫低谷中站起身，伤口结痂，清新的空气重新回到肺腑。", "你正從過往的疲憊低谷中站起身，傷口結痂，清新的空氣重新回到肺腑。", "The worst is firmly behind you as steady renewal takes hold."),
            upAdvice: ("停止挽救早已结束的事，抬头迎接天边的日出。", "停止挽救早已結束的事，抬頭迎接天邊的日出。", "Accept full closure peacefully—only upward paths remain."),
            revAdvice: ("温柔拍去身上的尘土，轻装开启新篇章。", "溫柔拍去身上的塵土，輕裝開啟新篇章。", "Rise gently and rebuild with hard-won wisdom.")
        ),
        MinorSeed(
            suit: .swords, number: 11, polarity: .yes,
            upKW: (["敏锐好奇", "求知探索", "机智洞察"], ["敏銳好奇", "求知探索", "機智洞察"], ["Sharp Curiosity", "Alert Mind", "Fresh Ideas"]),
            revKW: (["心直口快", "流言杂音", "思绪跳跃"], ["心直口快", "流言雜音", "思緒跳躍"], ["Hasty Speech", "Scattered Logic", "Cynicism"]),
            upCore: ("清风吹拂下思维格外敏捷，适合学习新知、收集信息与捕捉关键线索。", "清風吹拂下思維格外敏捷，適合學習新知、收集資訊與捕捉關鍵線索。", "Quick-witted curiosity and keen observation uncover valuable insights."),
            revCore: ("脑子转得太快容易话赶话伤人，或被碎片化消息带偏注意力。", "腦子轉得太快容易話趕話傷人，或被碎片化消息帶偏注意力。", "Pause before firing off blunt replies; verify facts before reacting."),
            upAdvice: ("保持敏锐提问与学习欲，用理性照亮细节。", "保持敏銳提問與學習欲，用理性照亮細節。", "Ask smart questions and stay intellectually agile."),
            revAdvice: ("少一点锋芒毕露的吐槽，多一分沉稳核实。", "少一點鋒芒畢露的吐槽，多一分沉穩核實。", "Filter out noise and speak with thoughtful care.")
        ),
        MinorSeed(
            suit: .swords, number: 12, polarity: .yes,
            upKW: (["疾风破局", "高效直击", "思维锋锐"], ["疾風破局", "高效直擊", "思維鋒銳"], ["Swift Execution", "Laser Focus", "Directness"]),
            revKW: (["急躁冲撞", "忽略感受", "盲目求快"], ["急躁衝撞", "忽略感受", "盲目求快"], ["Abrasive Rush", "Tunnel Vision", "Reckless Speed"]),
            upCore: ("逆风驰骋、剑锋所指毫不含糊，极高的思维效率与决断力助你迅速攻克难关。", "逆風馳騁、劍鋒所指毫不含糊，極高的思維效率與決斷力助你迅速攻克難關。", "Laser-focused intellect charges straight to the solution without hesitation."),
            revCore: ("只顾追求速度与逻辑正确，容易撞伤身边人的情感温度。", "只顧追求速度與邏輯正確，容易撞傷身邊人的情感溫度。", "Slow your charge enough to consider human feelings and blind spots."),
            upAdvice: ("瞄准靶心果断推进，用清晰行动说话。", "瞄準靶心果斷推進，用清晰行動說話。", "Strike directly at the core problem with poised speed."),
            revAdvice: ("给锋利的执行力包上一层温和沟通的外衣。", "給鋒利的執行力包上一層溫和溝通的外衣。", "Pair sharp logic with empathy and pacing.")
        ),
        MinorSeed(
            suit: .swords, number: 13, polarity: .neutral,
            upKW: (["独立清醒", "边界分明", "洞若观火"], ["獨立清醒", "邊界分明", "洞若觀火"], ["Clear Boundaries", "Discernment", "Candid Wisdom"]),
            revKW: (["冷峻苛刻", "心防过重", "情绪结冰"], ["冷峻苛刻", "心防過重", "情緒結冰"], ["Coldness", "Overcritical", "Bitterness"]),
            upCore: ("历经世事后依然澄明通透，不被情绪裹挟，以清爽边界与精准洞察做出最优解。", "歷經世事後依然澄明通透，不被情緒裹挾，以清爽邊界與精準洞察做出最優解。", "Poised above the clouds, clear boundaries and candid truth protect what matters."),
            revCore: ("过度保护自己让态度显得有些冰冷严苛，适当放下防备不会削弱你的智慧。", "過度保護自己讓態度顯得有些冰冷嚴苛，適當放下防備不會削弱你的智慧。", "Soften icy criticism; clarity need not exclude warmth."),
            upAdvice: ("温和而坚定地表达真实原则，无需讨好。", "溫和而堅定地表達真實原則，無需討好。", "Speak candid truth with grace and firm boundaries."),
            revAdvice: ("允许心底留一点柔软，理性与温情并不矛盾。", "允許心底留一點柔軟，理性與溫情並不矛盾。", "Let compassion thaw overly rigid defenses.")
        ),
        MinorSeed(
            suit: .swords, number: 14, polarity: .yes,
            upKW: (["权威裁决", "战略全局", "客观公正"], ["權威裁決", "戰略全局", "客觀公正"], ["Strategic Authority", "Impartial Truth", "Master Logic"]),
            revKW: (["教条冷酷", "滥用逻辑", "刚愎自用"], ["教條冷酷", "濫用邏輯", "剛愎自用"], ["Rigid Dogma", "Harsh Judgment", "Intellectual Pride"]),
            upCore: ("站在最高逻辑与专业制高点，抽离一切偏见，给出清晰、严谨而权威的判断。", "站在最高邏輯與專業制高點，抽離一切偏見，給出清晰、嚴謹而權威的判斷。", "Command complex systems through impartial intellect, ethics, and strategic clarity."),
            revCore: ("纯靠冷冰冰的规则压人容易失去温度，谨防陷入自以为绝对正确的盲区。", "純靠冷冰冰的規則壓人容易失去溫度，謹防陷入自以為絕對正確的盲區。", "Guard against cold intellectual arrogance; listen to lived nuance."),
            upAdvice: ("用系统性思维、专业标准与公允原则拍板。", "用系統性思維、專業標準與公允原則拍板。", "Apply principled, objective strategy to resolve complexity."),
            revAdvice: ("在严谨逻辑之外，多留一分对人性的体察。", "在嚴謹邏輯之外，多留一分對人性的體察。", "Balance razor logic with humane understanding.")
        ),
    ]

    // MARK: - 14 Pentacles (Earth)
    private static let pentaclesSeeds: [MinorSeed] = [
        MinorSeed(
            suit: .pentacles, number: 1, polarity: .yes,
            upKW: (["丰盛种子", "务实新机", "稳固开端"], ["豐盛種子", "務實新機", "穩固開端"], ["Prosperous Seed", "Tangible Opportunity", "Grounded Start"]),
            revKW: (["错失良机", "根基未稳", "短视急利"], ["錯失良機", "根基未穩", "短視急利"], ["Missed Chance", "Shaky Ground", "Delayed Yield"]),
            upCore: ("一枚沉甸甸的金币落在花园入口，看得见摸得着的现实机遇与稳健丰盛正式生根。", "一枚沉甸甸的金幣落在花園入口，看得見摸得著的現實機遇與穩健豐盛正式生根。", "A golden seed of tangible prosperity, health, and grounded opportunity takes root."),
            revCore: ("好机会需要踏实承接，先夯实预算与执行细节，别因急功近利漏掉长远果实。", "好機會需要踏實承接，先夯實預算與執行細節，別因急功近利漏掉長遠果實。", "Strengthen practical groundwork before expecting immediate harvest."),
            upAdvice: ("稳稳接住这份现实机遇，用心浇灌它成长。", "穩穩接住這份現實機遇，用心澆灌它成長。", "Plant this concrete opportunity and tend it consistently."),
            revAdvice: ("检查可行性与安全垫，把基础打牢再投入。", "檢查可行性與安全墊，把基礎打牢再投入。", "Double-check fundamentals so your seed grows securely.")
        ),
        MinorSeed(
            suit: .pentacles, number: 2, polarity: .yes,
            upKW: (["灵活平衡", "多线从容", "顺应节奏"], ["靈活平衡", "多線從容", "順應節奏"], ["Agile Balance", "Juggling Priorities", "Adaptability"]),
            revKW: (["顾此失彼", "日程过载", "收支失调"], ["顧此失彼", "日程過載", "收支失調"], ["Dropped Balls", "Overextended", "Disorganized"]),
            upCore: ("在起伏波浪间轻盈流转两枚星币，只要保持弹性节奏，多线事务亦能游刃有余。", "在起伏波浪間輕盈流轉兩枚星幣，只要保持彈性節奏，多線事務亦能游刃有餘。", "Dance flexibly with shifting priorities—nimble rhythm keeps everything balanced."),
            revCore: ("手上同时抛接的球太多了，主动砍掉次要事项才能找回从容呼吸。", "手上同時拋接的球太多了，主動砍掉次要事項才能找回從容呼吸。", "Too many spinning plates threaten balance—simplify your schedule now."),
            upAdvice: ("保持幽默感与弹性，动态微调时间与精力配比。", "保持幽默感與彈性，動態微調時間與精力配比。", "Stay adaptable and adjust priorities smoothly in motion."),
            revAdvice: ("立刻做减法，先把最重要的一两颗球稳稳接住。", "立刻做減法，先把最重要的一兩顆球穩穩接住。", "Drop low-value commitments to restore equilibrium.")
        ),
        MinorSeed(
            suit: .pentacles, number: 3, polarity: .yes,
            upKW: (["匠心协作", "专业精进", "优势互补"], ["匠心協作", "專業精進", "優勢互補"], ["Team Craftsmanship", "Mastery", "Collaboration"]),
            revKW: (["配合脱节", "各自为战", "忽视细节"], ["配合脫節", "各自為戰", "忽視細節"], ["Misaligned Team", "Sloppy Craft", "Siloed Work"]),
            upCore: ("工匠与设计师在拱廊下默契共创，扎实手艺与专业互补正筑起高品质作品。", "工匠與設計師在拱廊下默契共創，紮實手藝與專業互補正築起高品質作品。", "Skilled collaboration and mutual respect elevate craftsmanship into lasting architecture."),
            revCore: ("团队分工或沟通标准尚未对齐，先统一目标与质量要求再动工。", "團隊分工或溝通標準尚未對齊，先統一目標與質量要求再動工。", "Clarify roles and quality standards to mend teamwork friction."),
            upAdvice: ("虚心融合各方专长，用过硬作品赢得口碑。", "虛心融合各方專長，用過硬作品贏得口碑。", "Collaborate openly and take pride in meticulous craft."),
            revAdvice: ("对齐彼此预期，打磨好容易被忽略的基础细节。", "對齊彼此預期，打磨好容易被忽略的基礎細節。", "Realign team communication and tighten quality control.")
        ),
        MinorSeed(
            suit: .pentacles, number: 4, polarity: .neutral,
            upKW: (["稳健守成", "财务安全", "克制谨慎"], ["穩健守成", "財務安全", "克制謹慎"], ["Security", "Conservation", "Holding Tight"]),
            revKW: (["适度松手", "打破匮乏感", "流通生机"], ["適度鬆手", "打破匱乏感", "流通生機"], ["Loosening Grip", "Generosity", "Financial Flow"]),
            upCore: ("稳稳护住手中积累能带来安全感，但也留意别因过度保守而锁死了活水流动。", "穩穩護住手中積累能帶來安全感，但也留意別因過度保守而鎖死了活水流動。", "Prudent saving protects stability, yet clutching too tightly blocks fresh circulation."),
            revCore: ("你正放下对失去的紧绷恐惧，适度分享、流动或断舍离反而让生活更宽裕。", "你正放下對失去的緊繃恐懼，適度分享、流動或斷捨離反而讓生活更寬裕。", "Releasing scarcity fear allows healthy exchange—while still guarding your budget."),
            upAdvice: ("守住核心安全垫的同时，允许资源适度良性流动。", "守住核心安全墊的同時，允許資源適度良性流動。", "Balance wise stewardship with openhanded trust."),
            revAdvice: ("区分「理性节俭」与「匮乏焦虑」，舒展身心。", "區分「理性節儉」與「匱乏焦慮」，舒展身心。", "Let go of rigid clinging while keeping sensible reserves.")
        ),
        MinorSeed(
            suit: .pentacles, number: 5, polarity: .no,
            upKW: (["短暂匮乏", "雪夜互助", "抬头见光"], ["短暫匱乏", "雪夜互助", "抬頭見光"], ["Temporary Hardship", "Seeking Support", "Warm Window"]),
            revKW: (["走出寒冬", "转机回暖", "重获援手"], ["走出寒冬", "轉機回暖", "重獲援手"], ["Recovery", "Accepting Help", "Warming Up"]),
            upCore: ("风雪虽冷，但身后彩绘窗内正亮着温暖灯光——别因骄傲或羞怯拒绝伸手求助。", "風雪雖冷，但身後彩繪窗內正亮著溫暖燈光——別因驕傲或羞怯拒絕伸手求助。", "Even in winter chill, a warm sanctuary glows right beside you—ask for support."),
            revCore: ("最吃紧的低潮正在过去，实质援助、财务回暖与信心正一步步回归。", "最吃緊的低潮正在過去，實質援助、財務回暖與信心正一步步回歸。", "Hardship eases as practical solutions and supportive allies appear."),
            upAdvice: ("抬头推开身旁那扇温暖的门，你并不孤单。", "抬頭推開身旁那扇溫暖的門，你並不孤單。", "Reach out to available allies instead of enduring cold alone."),
            revAdvice: ("珍惜回暖转机，稳步重建你的物质与心理安全感。", "珍惜回暖轉機，穩步重建你的物質與心理安全感。", "Step inside the warmth and rebuild steadily.")
        ),
        MinorSeed(
            suit: .pentacles, number: 6, polarity: .yes,
            upKW: (["善意流转", "施受平衡", "贵人扶持"], ["善意流轉", "施受平衡", "貴人扶持"], ["Generosity", "Reciprocity", "Fair Support"]),
            revKW: (["付出失衡", "附带条件", "讨好透支"], ["付出失衡", "附帶條件", "討好透支"], ["Unequal Exchange", "Strings Attached", "Overgiving"]),
            upCore: ("一手持秤一手馈赠，资源、善意与贵人支持正在公平流动中实现双赢。", "一手持秤一手饋贈，資源、善意與貴人支持正在公平流動中實現雙贏。", "Balanced generosity and mentorship circulate prosperity fairly in both directions."),
            revCore: ("检视关系或合作中的付出天平是否倾斜，避免带着委屈的单向讨好。", "檢視關係或合作中的付出天平是否傾斜，避免帶著委屈的單向討好。", "Watch for lopsided favors or unspoken strings attached."),
            upAdvice: ("有余力时慷慨助人，需要时也坦然接受善意。", "有餘力時慷慨助人，需要時也坦然接受善意。", "Give and receive support with equal grace."),
            revAdvice: ("让善意回归健康对等，先照顾好自身平衡。", "讓善意回歸健康對等，先照顧好自身平衡。", "Restore fair boundaries around time, money, and energy.")
        ),
        MinorSeed(
            suit: .pentacles, number: 7, polarity: .yes,
            upKW: (["耕耘静候", "阶段复盘", "长期复利"], ["耕耘靜候", "階段復盤", "長期複利"], ["Patient Harvest", "Assessment", "Long-Term Growth"]),
            revKW: (["急于求成", "怀疑投入", "调整耕作"], ["急於求成", "懷疑投入", "調整耕作"], ["Impatience", "Diminishing Returns", "Pruning"]),
            upCore: ("藤蔓已结出饱满星币，倚锄小憩审视长势——真正厚重的果实值得耐心等待熟透。", "藤蔓已結出飽滿星幣，倚鋤小憩審視長勢——真正厚重的果實值得耐心等待熟透。", "Pause by your thriving vines to assess long-term progress; patience ripens the harvest."),
            revCore: ("别每天把种子挖出来看长没长根，或及时修剪掉低效消耗的枝桠。", "別每天把種子挖出來看長沒長根，或及時修剪掉低效消耗的枝椏。", "Prune unproductive branches while giving healthy seeds time to mature."),
            upAdvice: ("信任复利的力量，做一次冷静的阶段性复盘。", "信任複利的力量，做一次冷靜的階段性復盤。", "Review your strategy calmly and let compound growth work."),
            revAdvice: ("优化投入方向，把耐心留给真正有潜力的土壤。", "優化投入方向，把耐心留給真正有潛力的土壤。", "Redirect effort toward higher-yield ground.")
        ),
        MinorSeed(
            suit: .pentacles, number: 8, polarity: .yes,
            upKW: (["专注匠心", "刻意练习", "精益求精"], ["專注匠心", "刻意練習", "精益求精"], ["Diligent Craft", "Skill Mastery", "Focus"]),
            revKW: (["机械重复", "完美主义卡壳", "敷衍倦怠"], ["機械重複", "完美主義卡殼", "敷衍倦怠"], ["Tedium", "Perfectionism", "Burned-Out Routine"]),
            upCore: ("沉浸在心流中一锤一凿打磨技艺，日复一日的专注正在铸就不可替代的专业壁垒。", "沉浸在心流中一錘一鑿打磨技藝，日復一日的專注正在鑄就不可替代的專業壁壘。", "Quiet, focused dedication refines raw skill into unmistakable mastery."),
            revCore: ("警惕陷入没有思考的机械重复，或因吹毛求疵迟迟不敢交付作品。", "警惕陷入沒有思考的機械重複，或因吹毛求疵遲遲不敢交付作品。", "Avoid mindless grind or perfectionist paralysis—reconnect craft with purpose."),
            upAdvice: ("沉下心打磨手头这一件作品，时间不会辜负匠心。", "沉下心打磨手頭這一件作品，時間不會辜負匠心。", "Immerse yourself in deliberate practice and quality."),
            revAdvice: ("升级学习方法，在精进的同时抬头看路。", "升級學習方法，在精進的同時抬頭看路。", "Refresh stale routines and ship completed work.")
        ),
        MinorSeed(
            suit: .pentacles, number: 9, polarity: .yes,
            upKW: (["优雅独立", "丰裕自在", "自我成就"], ["優雅獨立", "豐裕自在", "自我成就"], ["Self-Sufficiency", "Refined Abundance", "Grace"]),
            revKW: (["工作狂透支", "依赖隐忧", "虚荣消费"], ["工作狂透支", "依賴隱憂", "虛榮消費"], ["Overwork", "hollow Luxury", "Independence Check"]),
            upCore: ("漫步在亲手栽种的丰饶庄园，经济独立、精神自足与从容品味尽在掌握。", "漫步在親手栽種的豐饒莊園，經濟獨立、精神自足與從容品味盡在掌握。", "Savor self-made abundance, dignified independence, and refined leisure."),
            revCore: ("拥有丰厚成果却忘了停下来享受生活，或需加固真正独立的底气。", "擁有豐厚成果卻忘了停下來享受生活，或需加固真正獨立的底氣。", "Ensure material success buys genuine freedom rather than endless hustle."),
            upAdvice: ("犒赏自己一路以来的自律，优雅享受独处与丰盈。", "犒賞自己一路以來的自律，優雅享受獨處與豐盈。", "Reward your discipline and relish independent peace."),
            revAdvice: ("减少为他人眼光买单，筑牢属于自己的独立花园。", "減少為他人眼光買單，築牢屬於自己的獨立花園。", "Invest in real autonomy over outward display.")
        ),
        MinorSeed(
            suit: .pentacles, number: 10, polarity: .yes,
            upKW: (["基业长青", "传承富足", "稳固圆满"], ["基業長青", "傳承富足", "穩固圓滿"], ["Lasting Legacy", "Prosperity", "Generational Stability"]),
            revKW: (["价值观摩擦", "短期短视", "财务重整"], ["價值觀摩擦", "短期短視", "財務重整"], ["Short-Termism", "Family Friction", "Restructuring"]),
            upCore: ("历经时间沉淀的深厚富足与安稳根基，你的建设正惠及长远未来与身边所爱之人。", "歷經時間沉澱的深厚富足與安穩根基，你的建設正惠及長遠未來與身邊所愛之人。", "Enduring prosperity, rooted security, and shared legacy stand on rock-solid ground."),
            revCore: ("别为短期小利动摇长远根基，家庭或团队关于资源分配宜坦诚对齐。", "別為短期小利動搖長遠根基，家庭或團隊關於資源分配宜坦誠對齊。", "Protect long-term foundations against short-sighted shortcuts or disputes."),
            upAdvice: ("以十年为尺度做决定，建设能够穿越周期的价值。", "以十年為尺度做決定，建設能夠穿越週期的價值。", "Build with permanence and long-horizon stewardship."),
            revAdvice: ("温和厘清共同财务边界，守住长远基本盘。", "溫和釐清共同財務邊界，守住長遠基本盤。", "Align shared financial expectations transparently.")
        ),
        MinorSeed(
            suit: .pentacles, number: 11, polarity: .yes,
            upKW: (["踏实求学", "专注新技", "务实起步"], ["踏實求學", "專注新技", "務實起步"], ["Studious Growth", "Practical Plan", "Apprenticeship"]),
            revKW: (["拖延分心", "纸上谈兵", "缺乏落地"], ["拖延分心", "紙上談兵", "缺乏落地"], ["Procrastination", "Unfocused", "Stalled Plan"]),
            upCore: ("双手捧起星币认真钻研，考证进修、技能提升或一份脚踏实地的新计划正稳步开启。", "雙手捧起星幣認真鑽研，考證進修、技能提升或一份腳踏實地的新計畫正穩步開啟。", "Earnest study and practical planning lay reliable bricks for future success."),
            revCore: ("收集了太多资料却迟迟未动手实践，用每天三十分钟的微行动打破拖延。", "收集了太多資料卻遲遲未動手實踐，用每天三十分鐘的微行動打破拖延。", "Turn passive study into daily hands-on execution."),
            upAdvice: ("保持谦逊好学，把新知识立刻应用到现实小事中。", "保持謙遜好學，把新知識立刻應用到現實小事中。", "Learn methodically and build tangible proof of work."),
            revAdvice: ("放下完美准备的执念，今天就开始第一课。", "放下完美準備的執念，今天就開始第一課。", "Start small today rather than over-preparing forever.")
        ),
        MinorSeed(
            suit: .pentacles, number: 12, polarity: .yes,
            upKW: (["稳扎稳打", "信守承诺", "日拱一卒"], ["穩紮穩打", "信守承諾", "日拱一卒"], ["Steady Reliability", "Persistence", "Follow-Through"]),
            revKW: (["墨守成规", "节奏沉闷", "固执停滞"], ["墨守成規", "節奏沉悶", "固執停滯"], ["Stuck in Rut", "Stubbornness", "Zero Risk"]),
            upCore: ("虽不追求炫目速度，但每一步都踏在坚实土壤上，极致的靠谱终将抵达终点。", "雖不追求炫目速度，但每一步都踏在堅實土壤上，極致的靠譜終將抵達終點。", "Unwavering consistency and dependable routines carry complex goals across the line."),
            revCore: ("稳健若变成拒绝一切变化的死板惯性，就会错失优化提效的良机。", "穩健若變成拒絕一切變化的死板慣性，就會錯失優化提效的良機。", "Refresh overly rigid routines with a breath of innovation."),
            upAdvice: ("相信日拱一卒的力量，做最值得信赖的长期主义者。", "相信日拱一卒的力量，做最值得信賴的長期主義者。", "Keep showing up steadily—consistency wins the marathon."),
            revAdvice: ("在稳固节奏里加入一点新方法，打破枯燥感。", "在穩固節奏裡加入一點新方法，打破枯燥感。", "Loosen stubborn habits to welcome smarter tools.")
        ),
        MinorSeed(
            suit: .pentacles, number: 13, polarity: .yes,
            upKW: (["温暖丰饶", "务实关怀", "从容持家"], ["溫暖豐饒", "務實關懷", "從容持家"], ["Grounded Nurture", "Practical Abundance", "Hospitality"]),
            revKW: (["操劳过度", "安全感焦虑", "忽视自我"], ["操勞過度", "安全感焦慮", "忽視自我"], ["Self-Neglect", "Material Worry", "Overburdened Care"]),
            upCore: ("兼具烟火气的温暖与务实智慧，把工作与生活打理得井井有条、丰盈安心。", "兼具煙火氣的溫暖與務實智慧，把工作與生活打理得井井有條、豐盈安心。", "Warm, down-to-earth wisdom creates a thriving home, body, and livelihood."),
            revCore: ("操心完所有人的饮食起居与现实琐事，请记得停下来好好犒劳自己。", "操心完所有人的飲食起居與現實瑣事，請記得停下來好好犒勞自己。", "Stop putting yourself last on the care list—tend your own comfort."),
            upAdvice: ("吃好睡好、打理好身边空间，踏实的生活最养人。", "吃好睡好、打理好身邊空間，踏實的生活最養人。", "Ground yourself through nourishing routines and practical care."),
            revAdvice: ("放下多余的物质担忧，把温柔照顾分给自己一半。", "放下多餘的物質擔憂，把溫柔照顧分給自己一半。", "Rebalance caregiving with restorative self-tenderness.")
        ),
        MinorSeed(
            suit: .pentacles, number: 14, polarity: .yes,
            upKW: (["丰盛掌舵", "稳健经营", "厚重格局"], ["豐盛掌舵", "穩健經營", "厚重格局"], ["Abundant Stewardship", "Enterprise", "Trusted Pillar"]),
            revKW: (["唯利是图", "固执保守", "物质焦虑"], ["唯利是圖", "固執保守", "物質焦慮"], ["Material Rigidity", "Control", "Stubborn Conservatism"]),
            upCore: ("坐拥丰茂庄园的沉稳实干家，用卓越的资源经营能力为自己与身边人撑起坚实庇护。", "坐擁豐茂莊園的沉穩實幹家，用卓越的資源經營能力為自己與身邊人撐起堅實庇護。", "Seasoned stewardship turns patient enterprise into generous, rock-solid prosperity."),
            revCore: ("别让账面数字绑架了生活的全部意义，守成之余亦要保持胸怀豁达。", "別讓帳面數字綁架了生活的全部意義，守成之餘亦要保持胸懷豁達。", "Measure wealth by quality of life and generosity, not rigid control alone."),
            upAdvice: ("以长期稳健的商业智慧经营资源，厚德载物。", "以長期穩健的商業智慧經營資源，厚德載物。", "Steward your resources patiently and share abundance wisely."),
            revAdvice: ("松开对控制感的执念，真正的富足是内心的笃定。", "鬆開對控制感的執念，真正的富足是內心的篤定。", "Relax rigid control and trust the solid foundation beneath you.")
        ),
    ]
}
