import Foundation

public enum LunarPhaseKind: String, Codable, Sendable, CaseIterable {
    case newMoon
    case waxingCrescent
    case firstQuarter
    case waxingGibbous
    case fullMoon
    case waningGibbous
    case lastQuarter
    case waningCrescent
}

public struct MoonPhaseSnapshot: Codable, Sendable, Equatable {
    public let phase: LunarPhaseKind
    public let illuminationPercent: Int
    public let ageDays: Double
    public let symbolName: String
    public let name: LocalizedText
    public let ritualGuidance: LocalizedText

    public init(
        phase: LunarPhaseKind,
        illuminationPercent: Int,
        ageDays: Double,
        symbolName: String,
        name: LocalizedText,
        ritualGuidance: LocalizedText
    ) {
        self.phase = phase
        self.illuminationPercent = illuminationPercent
        self.ageDays = ageDays
        self.symbolName = symbolName
        self.name = name
        self.ritualGuidance = ritualGuidance
    }
}

public struct BirthTarotReading: Codable, Sendable, Equatable {
    public let birthYear: Int
    public let birthMonth: Int
    public let birthDay: Int
    public let referenceYear: Int
    /// Major Arcana index (0...21) representing outer expression & life strategy
    public let personalityMajorNumber: Int
    /// Major Arcana index (0...21) representing core spiritual essence
    public let soulMajorNumber: Int
    /// Major Arcana index (0...21) representing the current year's theme
    public let yearlyMajorNumber: Int

    public init(
        birthYear: Int,
        birthMonth: Int,
        birthDay: Int,
        referenceYear: Int,
        personalityMajorNumber: Int,
        soulMajorNumber: Int,
        yearlyMajorNumber: Int
    ) {
        self.birthYear = birthYear
        self.birthMonth = birthMonth
        self.birthDay = birthDay
        self.referenceYear = referenceYear
        self.personalityMajorNumber = personalityMajorNumber
        self.soulMajorNumber = soulMajorNumber
        self.yearlyMajorNumber = yearlyMajorNumber
    }
}

public enum TarotAstrologyEngine {
    /// Astronomical synodic month in days
    private static let synodicMonthDays = 29.530588853
    /// Known reference New Moon: 2000-01-06 18:14 UTC (Unix timestamp 947182440)
    private static let referenceNewMoonUnix: TimeInterval = 947_182_440

    public static func moonPhase(at date: Date = Date()) -> MoonPhaseSnapshot {
        let elapsedDays = (date.timeIntervalSince1970 - referenceNewMoonUnix) / 86_400.0
        var cycle = elapsedDays.truncatingRemainder(dividingBy: synodicMonthDays)
        if cycle < 0 { cycle += synodicMonthDays }

        let progress = cycle / synodicMonthDays // 0..<1
        let illumination = Int(((1.0 - cos(2.0 * .pi * progress)) * 50.0).rounded())

        let phase: LunarPhaseKind
        let symbol: String
        let name: LocalizedText
        let tip: LocalizedText

        switch progress {
        case 0.0..<0.0625, 0.9375...1.0:
            phase = .newMoon
            symbol = "moonphase.new.moon"
            name = LocalizedText(zhCN: "朔月 · 新月", zhTW: "朔月 · 新月", en: "New Moon")
            tip = LocalizedText(
                zhCN: "适合播种新意图，开启「每日星谕」或设定新阶段目标。",
                zhTW: "適合播種新意圖，開啟「每日星諭」或設定新階段目標。",
                en: "Ideal for planting fresh intentions and opening new paths."
            )
        case 0.0625..<0.1875:
            phase = .waxingCrescent
            symbol = "moonphase.waxing.crescent"
            name = LocalizedText(zhCN: "蛾眉新月", zhTW: "蛾眉新月", en: "Waxing Crescent")
            tip = LocalizedText(
                zhCN: "能量初升，适合探索「二选一抉择」并凝聚第一份行动力。",
                zhTW: "能量初升，適合探索「二選一抉擇」並凝聚第一份行動力。",
                en: "Rising energy favors clarifying choices and taking first steps."
            )
        case 0.1875..<0.3125:
            phase = .firstQuarter
            symbol = "moonphase.first.quarter"
            name = LocalizedText(zhCN: "上弦月", zhTW: "上弦月", en: "First Quarter")
            tip = LocalizedText(
                zhCN: "跨越阻力的时刻，适合用「圣三角」审视当下行动与突破口。",
                zhTW: "跨越阻力的時刻，適合用「聖三角」審視當下行動與突破口。",
                en: "Time to overcome friction; use a Three-Card spread for action clarity."
            )
        case 0.3125..<0.4375:
            phase = .waxingGibbous
            symbol = "moonphase.waxing.gibbous"
            name = LocalizedText(zhCN: "盈凸月", zhTW: "盈凸月", en: "Waxing Gibbous")
            tip = LocalizedText(
                zhCN: "能量蓄满前夕，适合微调计划并倾听直觉。",
                zhTW: "能量蓄滿前夕，適合微調計畫並傾聽直覺。",
                en: "Refine details and listen closely to intuitive signals before culmination."
            )
        case 0.4375..<0.5625:
            phase = .fullMoon
            symbol = "moonphase.full.moon"
            name = LocalizedText(zhCN: "望月 · 满月", zhTW: "望月 · 滿月", en: "Full Moon")
            tip = LocalizedText(
                zhCN: "潜意识最为澄明，适合「凯尔特十字」或「维纳斯感情阵」深度照见真相。",
                zhTW: "潛意識最為澄明，適合「凱爾特十字」或「維納斯感情陣」深度照見真相。",
                en: "Peak clarity and emotion; ideal for Celtic Cross or relationship insight."
            )
        case 0.5625..<0.6875:
            phase = .waningGibbous
            symbol = "moonphase.waning.gibbous"
            name = LocalizedText(zhCN: "亏凸月", zhTW: "虧凸月", en: "Waning Gibbous")
            tip = LocalizedText(
                zhCN: "适合复盘与沉淀感恩，在命运手札记录近期的领悟。",
                zhTW: "適合復盤與沉澱感恩，在命運手札記錄近期的領悟。",
                en: "Reflect with gratitude and journal recent revelations."
            )
        case 0.6875..<0.8125:
            phase = .lastQuarter
            symbol = "moonphase.last.quarter"
            name = LocalizedText(zhCN: "下弦月", zhTW: "下弦月", en: "Last Quarter")
            tip = LocalizedText(
                zhCN: "断舍离与释怀之夜，适合觉察逆位牌带来的内在课题。",
                zhTW: "斷捨離與釋懷之夜，適合覺察逆位牌帶來的內在課題。",
                en: "Release stagnant patterns and embrace lessons from reversed cards."
            )
        default:
            phase = .waningCrescent
            symbol = "moonphase.waning.crescent"
            name = LocalizedText(zhCN: "残月 · 晦月", zhTW: "殘月 · 晦月", en: "Waning Crescent")
            tip = LocalizedText(
                zhCN: "静谧疗愈期，适合「身心灵牌阵」恢复内在秩序。",
                zhTW: "靜謐療癒期，適合「身心靈牌陣」恢復內在秩序。",
                en: "Restorative stillness; align inner balance with Mind-Body-Spirit."
            )
        }

        return MoonPhaseSnapshot(
            phase: phase,
            illuminationPercent: min(100, max(0, illumination)),
            ageDays: (cycle * 10).rounded() / 10.0,
            symbolName: symbol,
            name: name,
            ritualGuidance: tip
        )
    }

    /// Computes Personality, Soul, and Yearly Major Arcana (0...21) via classic Tarot numerology.
    public static func calculateBirthTarot(
        birthDate: Date,
        referenceYear: Int? = nil,
        calendar: Calendar = Calendar(identifier: .gregorian)
    ) -> BirthTarotReading {
        let comps = calendar.dateComponents([.year, .month, .day], from: birthDate)
        let year = max(1900, min(2100, comps.year ?? 2000))
        let month = max(1, min(12, comps.month ?? 1))
        let day = max(1, min(31, comps.day ?? 1))
        let targetYear = referenceYear ?? (calendar.dateComponents([.year], from: Date()).year ?? 2026)

        let rawSum = digitSum(year) + digitSum(month) + digitSum(day)
        var personality = rawSum
        while personality > 22 {
            personality = digitSum(personality)
        }

        let soul: Int
        if personality == 22 {
            // 22 corresponds to 0 (The Fool) as Personality, 4 (The Emperor, 2+2) as Soul
            soul = 4
        } else if personality >= 10 {
            let reduced = digitSum(personality)
            soul = reduced == 10 ? 1 : reduced
        } else {
            // Single-digit birth sum: Soul & Personality share core, higher octave (+9 or +10) reveals outer mirror
            soul = personality
        }

        let normalizedPersonality = personality == 22 ? 0 : personality
        let normalizedSoul = soul == 22 ? 0 : soul

        var yearSum = digitSum(targetYear) + digitSum(month) + digitSum(day)
        while yearSum > 22 {
            yearSum = digitSum(yearSum)
        }
        let normalizedYear = yearSum == 22 ? 0 : yearSum

        return BirthTarotReading(
            birthYear: year,
            birthMonth: month,
            birthDay: day,
            referenceYear: targetYear,
            personalityMajorNumber: normalizedPersonality,
            soulMajorNumber: normalizedSoul,
            yearlyMajorNumber: normalizedYear
        )
    }

    private static func digitSum(_ value: Int) -> Int {
        var remaining = abs(value)
        var sum = 0
        while remaining > 0 {
            sum += remaining % 10
            remaining /= 10
        }
        return sum
    }
}
