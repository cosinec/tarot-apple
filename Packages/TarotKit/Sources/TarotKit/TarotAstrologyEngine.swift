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
                zhCN: "适合开始新计划，定一个小目标。",
                zhTW: "適合開始新計畫，定一個小目標。",
                en: "Good for starting something new. Set one small goal."
            )
        case 0.0625..<0.1875:
            phase = .waxingCrescent
            symbol = "moonphase.waxing.crescent"
            name = LocalizedText(zhCN: "蛾眉新月", zhTW: "蛾眉新月", en: "Waxing Crescent")
            tip = LocalizedText(
                zhCN: "适合做个小决定，先迈出第一步。",
                zhTW: "適合做個小決定，先邁出第一步。",
                en: "Good for a small decision and a first step."
            )
        case 0.1875..<0.3125:
            phase = .firstQuarter
            symbol = "moonphase.first.quarter"
            name = LocalizedText(zhCN: "上弦月", zhTW: "上弦月", en: "First Quarter")
            tip = LocalizedText(
                zhCN: "事情可能会卡一下，适合抽 3 张牌看看卡在哪。",
                zhTW: "事情可能會卡一下，適合抽 3 張牌看看卡在哪。",
                en: "Things may stall a bit. A three-card reading can show where."
            )
        case 0.3125..<0.4375:
            phase = .waxingGibbous
            symbol = "moonphase.waxing.gibbous"
            name = LocalizedText(zhCN: "盈凸月", zhTW: "盈凸月", en: "Waxing Gibbous")
            tip = LocalizedText(
                zhCN: "适合调整计划的细节。",
                zhTW: "適合調整計畫的細節。",
                en: "Good for adjusting the details of a plan."
            )
        case 0.4375..<0.5625:
            phase = .fullMoon
            symbol = "moonphase.full.moon"
            name = LocalizedText(zhCN: "望月 · 满月", zhTW: "望月 · 滿月", en: "Full Moon")
            tip = LocalizedText(
                zhCN: "适合问重要的事，可以抽 5 张牌仔细看。",
                zhTW: "適合問重要的事，可以抽 5 張牌仔細看。",
                en: "Good for asking about something important. Try five cards."
            )
        case 0.5625..<0.6875:
            phase = .waningGibbous
            symbol = "moonphase.waning.gibbous"
            name = LocalizedText(zhCN: "亏凸月", zhTW: "虧凸月", en: "Waning Gibbous")
            tip = LocalizedText(
                zhCN: "适合回顾最近的事，翻翻以前的记录。",
                zhTW: "適合回顧最近的事，翻翻以前的紀錄。",
                en: "Good for looking back and reading old entries."
            )
        case 0.6875..<0.8125:
            phase = .lastQuarter
            symbol = "moonphase.last.quarter"
            name = LocalizedText(zhCN: "下弦月", zhTW: "下弦月", en: "Last Quarter")
            tip = LocalizedText(
                zhCN: "适合放下一些事，整理一下心情。",
                zhTW: "適合放下一些事，整理一下心情。",
                en: "Good for letting something go and sorting out how you feel."
            )
        default:
            phase = .waningCrescent
            symbol = "moonphase.waning.crescent"
            name = LocalizedText(zhCN: "残月 · 晦月", zhTW: "殘月 · 晦月", en: "Waning Crescent")
            tip = LocalizedText(
                zhCN: "适合休息，别给自己太多压力。",
                zhTW: "適合休息，別給自己太多壓力。",
                en: "Rest. Don't put too much on yourself."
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
