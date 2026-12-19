import Foundation

public enum HabitTrackingType: String, Codable, CaseIterable, Sendable {
    case checkbox = "CHECKBOX"
    case counter = "COUNTER"
}

public struct HabitIconOption: Identifiable, Sendable {
    public let key: String
    public let label: String
    public let sfSymbol: String
    public var id: String { key }
}

public let HABIT_ICON_OPTIONS: [HabitIconOption] = [
    HabitIconOption(key: "bedtime", label: "Malam", sfSymbol: "moon.stars.fill"),
    HabitIconOption(key: "wb_sunny", label: "Pagi", sfSymbol: "sunrise.fill"),
    HabitIconOption(key: "volunteer", label: "Sedekah", sfSymbol: "heart.circle.fill"),
    HabitIconOption(key: "light_mode", label: "Dhuha", sfSymbol: "sun.max.fill"),
    HabitIconOption(key: "nights_stay", label: "Petang", sfSymbol: "sunset.fill"),
    HabitIconOption(key: "menu_book", label: "Tilawah", sfSymbol: "book.closed.fill"),
    HabitIconOption(key: "mosque", label: "Sholat", sfSymbol: "building.columns.fill"),
    HabitIconOption(key: "auto_awesome", label: "Sunnah", sfSymbol: "sparkles"),
    HabitIconOption(key: "favorite", label: "Sholawat", sfSymbol: "heart.fill"),
    HabitIconOption(key: "self_improvement", label: "Dzikir", sfSymbol: "figure.mind.and.body"),
    HabitIconOption(key: "schedule", label: "Waktu", sfSymbol: "clock.fill"),
    HabitIconOption(key: "check", label: "Umum", sfSymbol: "checkmark.circle.fill")
]

public func sfSymbolForIconKey(_ key: String) -> String {
    HABIT_ICON_OPTIONS.first(where: { $0.key == key })?.sfSymbol ?? "checkmark.circle.fill"
}

/// User-customizable daily worship habit item.
public struct HabitItem: Identifiable, Codable, Equatable, Sendable {
    public let id: String
    public var name: String
    public var subtitle: String
    public var type: HabitTrackingType
    public var targetValue: Int
    public var unit: String
    public var iconKey: String
    public var sortOrder: Int
    public var isActive: Bool

    public init(
        id: String,
        name: String,
        subtitle: String = "",
        type: HabitTrackingType = .checkbox,
        targetValue: Int = 1,
        unit: String = "",
        iconKey: String = "check",
        sortOrder: Int = 0,
        isActive: Bool = true
    ) {
        self.id = id
        self.name = name
        self.subtitle = subtitle
        self.type = type
        self.targetValue = targetValue
        self.unit = unit
        self.iconKey = iconKey
        self.sortOrder = sortOrder
        self.isActive = isActive
    }

    public var safeTarget: Int {
        type == .checkbox ? 1 : max(1, targetValue)
    }

    public var displayUnit: String {
        unit.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public var shortTypeBadge: String {
        if type == .checkbox {
            return "Centang"
        } else {
            let suffix = displayUnit.isEmpty ? "" : " \(displayUnit)"
            return "Target \(safeTarget)\(suffix)"
        }
    }

    public var sfSymbol: String {
        sfSymbolForIconKey(iconKey)
    }
}

/// Default 6 worship items seeded on fresh install and v1 -> v2 migration.
public func defaultHabits() -> [HabitItem] {
    [
        HabitItem(
            id: "tahajud",
            name: "Tahajud",
            subtitle: "Qiyamul lail sepertiga malam akhir",
            type: .checkbox,
            targetValue: 1,
            unit: "",
            iconKey: "bedtime",
            sortOrder: 0,
            isActive: true
        ),
        HabitItem(
            id: "matsurot_pagi",
            name: "Matsurot Pagi",
            subtitle: "Dzikir Al-Ma'tsurat pagi",
            type: .checkbox,
            targetValue: 1,
            unit: "",
            iconKey: "wb_sunny",
            sortOrder: 1,
            isActive: true
        ),
        HabitItem(
            id: "sedekah_subuh",
            name: "Sedekah Subuh",
            subtitle: "Berbagi di waktu subuh",
            type: .checkbox,
            targetValue: 1,
            unit: "",
            iconKey: "volunteer",
            sortOrder: 2,
            isActive: true
        ),
        HabitItem(
            id: "dhuha",
            name: "Dhuha",
            subtitle: "Sholat sunnah dhuha",
            type: .checkbox,
            targetValue: 1,
            unit: "",
            iconKey: "light_mode",
            sortOrder: 3,
            isActive: true
        ),
        HabitItem(
            id: "matsurot_petang",
            name: "Matsurot Petang",
            subtitle: "Dzikir Al-Ma'tsurat petang",
            type: .checkbox,
            targetValue: 1,
            unit: "",
            iconKey: "nights_stay",
            sortOrder: 4,
            isActive: true
        ),
        HabitItem(
            id: "ngaji",
            name: "Ngaji Al-Qur'an",
            subtitle: "Tilawah harian (1 juz ≈ 20 halaman)",
            type: .counter,
            targetValue: 20,
            unit: "hal",
            iconKey: "menu_book",
            sortOrder: 5,
            isActive: true
        )
    ]
}

/// Ready-to-add preset Islamic habits for quick customization.
public let PRESET_HABIT_SUGGESTIONS: [HabitItem] = [
    HabitItem(
        id: "preset_rawatib",
        name: "Sholat Rawatib",
        subtitle: "Sunnah qobliyah & ba'diyah",
        type: .checkbox,
        targetValue: 1,
        iconKey: "mosque"
    ),
    HabitItem(
        id: "preset_puasa",
        name: "Puasa Sunnah",
        subtitle: "Senin-Kamis / Ayyamul Bidh",
        type: .checkbox,
        targetValue: 1,
        iconKey: "auto_awesome"
    ),
    HabitItem(
        id: "preset_istighfar",
        name: "Istighfar 100x",
        subtitle: "Memohon ampun setiap hari",
        type: .counter,
        targetValue: 100,
        unit: "kali",
        iconKey: "self_improvement"
    ),
    HabitItem(
        id: "preset_sholawat",
        name: "Sholawat 100x",
        subtitle: "Sholawat atas Nabi ﷺ",
        type: .counter,
        targetValue: 100,
        unit: "kali",
        iconKey: "favorite"
    ),
    HabitItem(
        id: "preset_subuh_berjamaah",
        name: "Subuh Berjamaah",
        subtitle: "Sholat subuh tepat waktu berjamaah",
        type: .checkbox,
        targetValue: 1,
        iconKey: "schedule"
    ),
    HabitItem(
        id: "preset_dzikir_sholat",
        name: "Dzikir Ba'da Sholat",
        subtitle: "Wirid rutin setelah sholat fardhu",
        type: .checkbox,
        targetValue: 1,
        iconKey: "check"
    ),
    HabitItem(
        id: "preset_witir",
        name: "Sholat Witir",
        subtitle: "Penutup sholat malam",
        type: .checkbox,
        targetValue: 1,
        iconKey: "nights_stay"
    ),
    HabitItem(
        id: "preset_hafalan",
        name: "Hafalan Qur'an",
        subtitle: "Murojaah atau tambah hafalan harian",
        type: .counter,
        targetValue: 5,
        unit: "ayat",
        iconKey: "menu_book"
    )
]

/// Legacy v1 record kept strictly for one-time lossless migration.
public struct LegacyDailyMutabaahV1: Codable, Sendable {
    public let dateKey: String
    public let tahajud: Bool
    public let matsurotPagi: Bool
    public let sedekahSubuh: Bool
    public let dhuha: Bool
    public let matsurotPetang: Bool
    public let ngajiPages: Int
}

/// Worship tracking record for a single calendar date (`yyyy-MM-dd`), backed by dynamic habits.
public struct DailyMutabaah: Equatable, Sendable {
    public let dateKey: String
    public let habits: [HabitItem]
    public var values: [String: Int]

    public init(
        dateKey: String,
        habits: [HabitItem],
        values: [String: Int] = [:]
    ) {
        self.dateKey = dateKey
        self.habits = habits
        self.values = values
    }

    public var totalItems: Int {
        habits.count
    }

    public func value(for habitId: String) -> Int {
        max(0, values[habitId] ?? 0)
    }

    public func isDone(_ habit: HabitItem) -> Bool {
        value(for: habit.id) >= habit.safeTarget
    }

    public func fraction(for habit: HabitItem) -> Double {
        let target = habit.safeTarget
        let current = min(value(for: habit.id), target)
        return min(max(Double(current) / Double(target), 0.0), 1.0)
    }

    public var completedCount: Int {
        habits.filter { isDone($0) }.count
    }

    public var isAllCompleted: Bool {
        !habits.isEmpty && completedCount == habits.count
    }

    public var hasAnyProgress: Bool {
        habits.contains { value(for: $0.id) > 0 }
    }

    public var progressFraction: Double {
        guard !habits.isEmpty else { return 0.0 }
        let sum = habits.reduce(0.0) { $0 + fraction(for: $1) }
        return min(max(sum / Double(habits.count), 0.0), 1.0)
    }

    public var progressPercent: Int {
        min(max(Int((progressFraction * 100.0).rounded()), 0), 100)
    }

    public func toggling(_ habit: HabitItem) -> DailyMutabaah {
        let nextVal = isDone(habit) ? 0 : habit.safeTarget
        return withValue(nextVal, for: habit.id)
    }

    public func withValue(_ newValue: Int, for habitId: String) -> DailyMutabaah {
        var copy = self
        let sanitized = max(0, newValue)
        if sanitized <= 0 {
            copy.values.removeValue(forKey: habitId)
        } else {
            copy.values[habitId] = sanitized
        }
        return copy
    }

    public static func empty(date: Date, habits: [HabitItem] = defaultHabits()) -> DailyMutabaah {
        DailyMutabaah(dateKey: MutabaahDate.dateKey(from: date), habits: habits, values: [:])
    }

    public static func empty(dateKey: String, habits: [HabitItem] = defaultHabits()) -> DailyMutabaah {
        DailyMutabaah(dateKey: dateKey, habits: habits, values: [:])
    }
}

public struct HabitStat: Identifiable, Equatable, Sendable {
    public let id: String
    public let label: String
    public let type: HabitTrackingType
    public let iconKey: String
    public let completedDays: Int
    public let totalDays: Int
    public let totalValue: Int
    public let targetValue: Int
    public let unit: String

    public init(
        id: String,
        label: String,
        type: HabitTrackingType,
        iconKey: String,
        completedDays: Int,
        totalDays: Int,
        totalValue: Int = 0,
        targetValue: Int = 1,
        unit: String = ""
    ) {
        self.id = id
        self.label = label
        self.type = type
        self.iconKey = iconKey
        self.completedDays = completedDays
        self.totalDays = totalDays
        self.totalValue = totalValue
        self.targetValue = targetValue
        self.unit = unit
    }

    public var completionRate: Double {
        guard totalDays > 0 else { return 0.0 }
        return min(max(Double(completedDays) / Double(totalDays), 0.0), 1.0)
    }

    public var completionPercent: Int {
        min(max(Int((completionRate * 100.0).rounded()), 0), 100)
    }
}

public struct CounterStat: Identifiable, Equatable, Sendable {
    public var id: String { habitId }
    public let habitId: String
    public let label: String
    public let totalValue: Int
    public let unit: String
    public let dailyTarget: Int
    public let completedDays: Int
    public let totalDays: Int
}

public struct ReportGrade: Equatable, Sendable {
    public let letter: String
    public let title: String
    public let message: String
}

public func evaluateReportGrade(_ averagePercent: Int) -> ReportGrade {
    switch averagePercent {
    case 90...:
        return ReportGrade(
            letter: "A",
            title: "Mumtaz",
            message: "MasyaAllah, istiqomah yang luar biasa. Pertahankan dan tingkatkan!"
        )
    case 75..<90:
        return ReportGrade(
            letter: "B+",
            title: "Jayyid Jiddan",
            message: "Alhamdulillah sangat baik. Sedikit lagi menuju kesempurnaan."
        )
    case 60..<75:
        return ReportGrade(
            letter: "B",
            title: "Jayyid",
            message: "Langkah yang bagus dan stabil. Fokus perbaiki amalan yang sering terlewat."
        )
    case 40..<60:
        return ReportGrade(
            letter: "C",
            title: "Maqbul",
            message: "Cukup baik sebagai fondasi. Yuk tingkatkan ritme sedikit demi sedikit."
        )
    case 1..<40:
        return ReportGrade(
            letter: "D",
            title: "Perlu Fokus",
            message: "Jangan berkecil hati, mulai lagi dari amalan paling ringan setiap hari."
        )
    default:
        return ReportGrade(
            letter: "-",
            title: "Belum Ada Data",
            message: "Mulai centang amalan harian untuk melihat rapot perkembanganmu."
        )
    }
}

public struct WeeklySummary: Equatable, Sendable {
    public let weekStart: Date
    public let weekEnd: Date
    public let days: [DailyMutabaah]
    public let elapsedDaysCount: Int
    public let averagePercent: Int
    public let previousAveragePercent: Int?
    public let perfectDays: Int
    public let totalCheckoffs: Int
    public let totalHabitsCount: Int
    public let habitStats: [HabitStat]
    public let counterStats: [CounterStat]
}

public struct YearMonthValue: Equatable, Hashable, Sendable {
    public let year: Int
    public let month: Int

    public init(year: Int, month: Int) {
        self.year = year
        self.month = month
    }

    public static func current(for date: Date = Date()) -> YearMonthValue {
        let comps = MutabaahDate.calendar.dateComponents([.year, .month], from: date)
        return YearMonthValue(year: comps.year ?? 2026, month: comps.month ?? 1)
    }

    public func addingMonths(_ offset: Int) -> YearMonthValue {
        guard let first = firstDayDate,
              let shifted = MutabaahDate.calendar.date(byAdding: .month, value: offset, to: first) else {
            return self
        }
        return YearMonthValue.current(for: shifted)
    }

    public var firstDayDate: Date? {
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = 1
        return MutabaahDate.calendar.date(from: comps)
    }

    public var numberOfDays: Int {
        guard let first = firstDayDate,
              let range = MutabaahDate.calendar.range(of: .day, in: .month, for: first) else {
            return 30
        }
        return range.count
    }

    public func isBefore(_ other: YearMonthValue) -> Bool {
        if year != other.year { return year < other.year }
        return month < other.month
    }

    public func isAfter(_ other: YearMonthValue) -> Bool {
        if year != other.year { return year > other.year }
        return month > other.month
    }
}

public struct MonthlySummary: Equatable, Sendable {
    public let yearMonth: YearMonthValue
    public let days: [DailyMutabaah]
    public let elapsedDaysCount: Int
    public let averagePercent: Int
    public let previousAveragePercent: Int?
    public let perfectDays: Int
    public let totalCheckoffs: Int
    public let totalHabitsCount: Int
    public let bestStreakInMonth: Int
    public let habitStats: [HabitStat]
    public let counterStats: [CounterStat]
}

public struct MonthlyBucket: Identifiable, Equatable, Sendable {
    public var id: String { "\(yearMonth.year)-\(yearMonth.month)" }
    public let yearMonth: YearMonthValue
    public let averagePercent: Int
    public let elapsedDaysCount: Int
    public let perfectDays: Int
    public let activeDaysCount: Int
    public let isFuture: Bool
}

public struct QuarterStat: Identifiable, Equatable, Sendable {
    public var id: Int { quarter }
    public let quarter: Int
    public let label: String
    public let rangeLabel: String
    public let averagePercent: Int
    public let perfectDays: Int
    public let elapsedDaysCount: Int
    public let isFuture: Bool
}

public struct YearlySummary: Equatable, Sendable {
    public let year: Int
    public let monthlyBuckets: [MonthlyBucket]
    public let quarterStats: [QuarterStat]
    public let elapsedDaysCount: Int
    public let activeDaysCount: Int
    public let averagePercent: Int
    public let previousAveragePercent: Int?
    public let perfectDays: Int
    public let bestStreakInYear: Int
    public let totalCheckoffs: Int
    public let totalHabitsCount: Int
    public let bestMonth: MonthlyBucket?
    public let habitStats: [HabitStat]
    public let counterStats: [CounterStat]
}

public func calculateCurrentStreak(
    completedDateKeys: Set<String>,
    today: Date = Date()
) -> Int {
    guard !completedDateKeys.isEmpty else { return 0 }
    let todayStart = MutabaahDate.startOfDay(today)
    let todayKey = MutabaahDate.dateKey(from: todayStart)

    var cursor = completedDateKeys.contains(todayKey)
        ? todayStart
        : MutabaahDate.addingDays(-1, to: todayStart)

    guard completedDateKeys.contains(MutabaahDate.dateKey(from: cursor)) else {
        return 0
    }

    var streak = 0
    while completedDateKeys.contains(MutabaahDate.dateKey(from: cursor)) {
        streak += 1
        cursor = MutabaahDate.addingDays(-1, to: cursor)
    }
    return streak
}

public func buildWeeklySummary(
    weekStart: Date,
    entriesByKey: [String: DailyMutabaah],
    habits: [HabitItem],
    today: Date = Date(),
    previousEntriesByKey: [String: DailyMutabaah]? = nil
) -> WeeklySummary {
    let start = MutabaahDate.startOfDay(weekStart)
    let todayKey = MutabaahDate.dateKey(from: today)

    let days: [DailyMutabaah] = (0..<7).map { offset in
        let date = MutabaahDate.addingDays(offset, to: start)
        let key = MutabaahDate.dateKey(from: date)
        return entriesByKey[key] ?? DailyMutabaah.empty(dateKey: key, habits: habits)
    }

    let elapsedDays = days.filter { $0.dateKey <= todayKey }
    let avgPercent = averageProgressPercent(elapsedDays)
    let perfectDays = elapsedDays.filter { $0.isAllCompleted }.count
    let totalCheckoffs = elapsedDays.reduce(0) { $0 + $1.completedCount }

    let previousAvg: Int? = previousEntriesByKey.flatMap { prevMap in
        let prevStart = MutabaahDate.addingWeeks(-1, to: start)
        let prevDays: [DailyMutabaah] = (0..<7).map { offset in
            let d = MutabaahDate.addingDays(offset, to: prevStart)
            let k = MutabaahDate.dateKey(from: d)
            return prevMap[k] ?? DailyMutabaah.empty(dateKey: k, habits: habits)
        }
        return computePreviousAverageIfPresent(prevDays)
    }

    return WeeklySummary(
        weekStart: start,
        weekEnd: MutabaahDate.addingDays(6, to: start),
        days: days,
        elapsedDaysCount: elapsedDays.count,
        averagePercent: avgPercent,
        previousAveragePercent: previousAvg,
        perfectDays: perfectDays,
        totalCheckoffs: totalCheckoffs,
        totalHabitsCount: habits.count,
        habitStats: buildHabitStats(habits: habits, elapsedDays: elapsedDays),
        counterStats: buildCounterStats(habits: habits, elapsedDays: elapsedDays)
    )
}

public func buildMonthlySummary(
    yearMonth: YearMonthValue,
    entriesByKey: [String: DailyMutabaah],
    habits: [HabitItem],
    today: Date = Date(),
    previousEntriesByKey: [String: DailyMutabaah]? = nil
) -> MonthlySummary {
    let totalMonthDays = yearMonth.numberOfDays
    let todayKey = MutabaahDate.dateKey(from: today)

    let days: [DailyMutabaah] = (1...totalMonthDays).map { day in
        let key = String(format: "%04d-%02d-%02d", yearMonth.year, yearMonth.month, day)
        return entriesByKey[key] ?? DailyMutabaah.empty(dateKey: key, habits: habits)
    }

    let elapsedDays = days.filter { $0.dateKey <= todayKey }
    let avgPercent = averageProgressPercent(elapsedDays)
    let perfectDays = elapsedDays.filter { $0.isAllCompleted }.count
    let totalCheckoffs = elapsedDays.reduce(0) { $0 + $1.completedCount }
    let bestStreak = calculateBestStreak(elapsedDays)

    let previousAvg: Int? = previousEntriesByKey.flatMap { prevMap in
        let prevMonth = yearMonth.addingMonths(-1)
        let prevDays: [DailyMutabaah] = (1...prevMonth.numberOfDays).map { day in
            let k = String(format: "%04d-%02d-%02d", prevMonth.year, prevMonth.month, day)
            return prevMap[k] ?? DailyMutabaah.empty(dateKey: k, habits: habits)
        }
        return computePreviousAverageIfPresent(prevDays)
    }

    return MonthlySummary(
        yearMonth: yearMonth,
        days: days,
        elapsedDaysCount: elapsedDays.count,
        averagePercent: avgPercent,
        previousAveragePercent: previousAvg,
        perfectDays: perfectDays,
        totalCheckoffs: totalCheckoffs,
        totalHabitsCount: habits.count,
        bestStreakInMonth: bestStreak,
        habitStats: buildHabitStats(habits: habits, elapsedDays: elapsedDays),
        counterStats: buildCounterStats(habits: habits, elapsedDays: elapsedDays)
    )
}

public func buildYearlySummary(
    year: Int,
    entriesByKey: [String: DailyMutabaah],
    habits: [HabitItem],
    today: Date = Date(),
    previousEntriesByKey: [String: DailyMutabaah]? = nil
) -> YearlySummary {
    let todayKey = MutabaahDate.dateKey(from: today)
    var allDays: [DailyMutabaah] = []
    var monthlyBuckets: [MonthlyBucket] = []

    for month in 1...12 {
        let ym = YearMonthValue(year: year, month: month)
        let firstKey = String(format: "%04d-%02d-01", year, month)
        let isFuture = firstKey > todayKey
        var monthDays: [DailyMutabaah] = []

        for day in 1...ym.numberOfDays {
            let key = String(format: "%04d-%02d-%02d", year, month, day)
            let entry = entriesByKey[key] ?? DailyMutabaah.empty(dateKey: key, habits: habits)
            monthDays.append(entry)
            allDays.append(entry)
        }

        let monthElapsed = monthDays.filter { $0.dateKey <= todayKey }
        monthlyBuckets.append(
            MonthlyBucket(
                yearMonth: ym,
                averagePercent: isFuture ? 0 : averageProgressPercent(monthElapsed),
                elapsedDaysCount: monthElapsed.count,
                perfectDays: monthElapsed.filter { $0.isAllCompleted }.count,
                activeDaysCount: monthElapsed.filter { $0.hasAnyProgress }.count,
                isFuture: isFuture
            )
        )
    }

    let elapsedDays = allDays.filter { $0.dateKey <= todayKey }
    let activeDaysCount = elapsedDays.filter { $0.hasAnyProgress }.count
    let avgPercent = averageProgressPercent(elapsedDays)
    let perfectDays = elapsedDays.filter { $0.isAllCompleted }.count
    let totalCheckoffs = elapsedDays.reduce(0) { $0 + $1.completedCount }
    let bestStreak = calculateBestStreak(elapsedDays)

    let quarterRanges = ["Jan–Mar", "Apr–Jun", "Jul–Sep", "Okt–Des"]
    let quarterStats: [QuarterStat] = (1...4).map { q in
        let startMonth = (q - 1) * 3 + 1
        let endMonth = startMonth + 2
        let qStartKey = String(format: "%04d-%02d-01", year, startMonth)
        let isFuture = qStartKey > todayKey
        let qElapsed = elapsedDays.filter { entry in
            let mPart = entry.dateKey.split(separator: "-")
            guard mPart.count == 3, let m = Int(mPart[1]) else { return false }
            return m >= startMonth && m <= endMonth
        }
        return QuarterStat(
            quarter: q,
            label: "Q\(q)",
            rangeLabel: quarterRanges[q - 1],
            averagePercent: isFuture ? 0 : averageProgressPercent(qElapsed),
            perfectDays: qElapsed.filter { $0.isAllCompleted }.count,
            elapsedDaysCount: qElapsed.count,
            isFuture: isFuture
        )
    }

    let bestMonth = monthlyBuckets
        .filter { !$0.isFuture && $0.activeDaysCount > 0 }
        .max { lhs, rhs in
            if lhs.averagePercent != rhs.averagePercent {
                return lhs.averagePercent < rhs.averagePercent
            }
            return lhs.perfectDays < rhs.perfectDays
        }

    let previousAvg: Int? = previousEntriesByKey.flatMap { prevMap in
        var prevDays: [DailyMutabaah] = []
        for month in 1...12 {
            let ym = YearMonthValue(year: year - 1, month: month)
            for day in 1...ym.numberOfDays {
                let k = String(format: "%04d-%02d-%02d", year - 1, month, day)
                prevDays.append(prevMap[k] ?? DailyMutabaah.empty(dateKey: k, habits: habits))
            }
        }
        return computePreviousAverageIfPresent(prevDays)
    }

    return YearlySummary(
        year: year,
        monthlyBuckets: monthlyBuckets,
        quarterStats: quarterStats,
        elapsedDaysCount: elapsedDays.count,
        activeDaysCount: activeDaysCount,
        averagePercent: avgPercent,
        previousAveragePercent: previousAvg,
        perfectDays: perfectDays,
        bestStreakInYear: bestStreak,
        totalCheckoffs: totalCheckoffs,
        totalHabitsCount: habits.count,
        bestMonth: bestMonth,
        habitStats: buildHabitStats(habits: habits, elapsedDays: elapsedDays),
        counterStats: buildCounterStats(habits: habits, elapsedDays: elapsedDays)
    )
}

private func averageProgressPercent(_ days: [DailyMutabaah]) -> Int {
    guard !days.isEmpty else { return 0 }
    let sum = days.reduce(0) { $0 + $1.progressPercent }
    return min(max(Int((Double(sum) / Double(days.count)).rounded()), 0), 100)
}

private func computePreviousAverageIfPresent(_ previousDays: [DailyMutabaah]) -> Int? {
    guard !previousDays.isEmpty else { return nil }
    guard previousDays.contains(where: { $0.hasAnyProgress }) else { return nil }
    return averageProgressPercent(previousDays)
}

private func calculateBestStreak(_ elapsedDays: [DailyMutabaah]) -> Int {
    var best = 0
    var running = 0
    for entry in elapsedDays {
        if entry.isAllCompleted {
            running += 1
            if running > best { best = running }
        } else {
            running = 0
        }
    }
    return best
}

private func buildHabitStats(habits: [HabitItem], elapsedDays: [DailyMutabaah]) -> [HabitStat] {
    let totalDays = elapsedDays.count
    return habits.map { habit in
        let completedDays = elapsedDays.filter { $0.isDone(habit) }.count
        let totalVal = elapsedDays.reduce(0) { $0 + $1.value(for: habit.id) }
        return HabitStat(
            id: habit.id,
            label: habit.name,
            type: habit.type,
            iconKey: habit.iconKey,
            completedDays: completedDays,
            totalDays: totalDays,
            totalValue: totalVal,
            targetValue: habit.safeTarget,
            unit: habit.displayUnit
        )
    }
}

private func buildCounterStats(habits: [HabitItem], elapsedDays: [DailyMutabaah]) -> [CounterStat] {
    let totalDays = elapsedDays.count
    return habits
        .filter { $0.type == .counter }
        .map { habit in
            CounterStat(
                habitId: habit.id,
                label: habit.name,
                totalValue: elapsedDays.reduce(0) { $0 + $1.value(for: habit.id) },
                unit: habit.displayUnit,
                dailyTarget: habit.safeTarget,
                completedDays: elapsedDays.filter { $0.isDone(habit) }.count,
                totalDays: totalDays
            )
        }
}
