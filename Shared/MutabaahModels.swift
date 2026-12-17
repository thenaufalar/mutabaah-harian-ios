import Foundation

public let NGAJI_TARGET_PAGES = 20
public let TOTAL_DAILY_ITEMS = 6

/// The 5 boolean worship checklist items in fixed display order.
public enum HabitType: String, CaseIterable, Identifiable, Codable, Sendable {
    case tahajud = "tahajud"
    case matsurotPagi = "matsurot_pagi"
    case sedekahSubuh = "sedekah_subuh"
    case dhuha = "dhuha"
    case matsurotPetang = "matsurot_petang"

    public var id: String { rawValue }

    public var label: String {
        switch self {
        case .tahajud: return "Tahajud"
        case .matsurotPagi: return "Matsurot Pagi"
        case .sedekahSubuh: return "Sedekah Subuh"
        case .dhuha: return "Dhuha"
        case .matsurotPetang: return "Matsurot Petang"
        }
    }

    public var shortLabel: String { label }

    public var subtitle: String {
        switch self {
        case .tahajud: return "Qiyamul lail sepertiga malam akhir"
        case .matsurotPagi: return "Dzikir Al-Ma'tsurat pagi"
        case .sedekahSubuh: return "Berbagi di waktu subuh"
        case .dhuha: return "Sholat sunnah dhuha"
        case .matsurotPetang: return "Dzikir Al-Ma'tsurat petang"
        }
    }

    public var sfSymbol: String {
        switch self {
        case .tahajud: return "moon.stars.fill"
        case .matsurotPagi: return "sunrise.fill"
        case .sedekahSubuh: return "heart.circle.fill"
        case .dhuha: return "sun.max.fill"
        case .matsurotPetang: return "sunset.fill"
        }
    }
}

/// Worship tracking record for a single calendar date (`yyyy-MM-dd`).
public struct DailyMutabaah: Codable, Equatable, Sendable {
    public let dateKey: String
    public var tahajud: Bool
    public var matsurotPagi: Bool
    public var sedekahSubuh: Bool
    public var dhuha: Bool
    public var matsurotPetang: Bool
    public var ngajiPages: Int

    public init(
        dateKey: String,
        tahajud: Bool = false,
        matsurotPagi: Bool = false,
        sedekahSubuh: Bool = false,
        dhuha: Bool = false,
        matsurotPetang: Bool = false,
        ngajiPages: Int = 0
    ) {
        self.dateKey = dateKey
        self.tahajud = tahajud
        self.matsurotPagi = matsurotPagi
        self.sedekahSubuh = sedekahSubuh
        self.dhuha = dhuha
        self.matsurotPetang = matsurotPetang
        self.ngajiPages = max(0, ngajiPages)
    }

    public var safeNgajiPages: Int {
        max(0, ngajiPages)
    }

    public var isNgajiDone: Bool {
        safeNgajiPages >= NGAJI_TARGET_PAGES
    }

    public var ngajiFraction: Double {
        Double(min(safeNgajiPages, NGAJI_TARGET_PAGES)) / Double(NGAJI_TARGET_PAGES)
    }

    public var booleanCompletedCount: Int {
        HabitType.allCases.filter { isDone($0) }.count
    }

    public var completedCount: Int {
        booleanCompletedCount + (isNgajiDone ? 1 : 0)
    }

    public var isAllCompleted: Bool {
        completedCount == TOTAL_DAILY_ITEMS
    }

    /// Smooth daily progress (0.0...1.0) counting each completed boolean habit as 1/6
    /// and partial Ngaji reading proportionally up to 1/6.
    public var progressFraction: Double {
        let raw = (Double(booleanCompletedCount) + ngajiFraction) / Double(TOTAL_DAILY_ITEMS)
        return min(max(raw, 0.0), 1.0)
    }

    public var progressPercent: Int {
        min(max(Int((progressFraction * 100.0).rounded()), 0), 100)
    }

    public func isDone(_ habit: HabitType) -> Bool {
        switch habit {
        case .tahajud: return tahajud
        case .matsurotPagi: return matsurotPagi
        case .sedekahSubuh: return sedekahSubuh
        case .dhuha: return dhuha
        case .matsurotPetang: return matsurotPetang
        }
    }

    public func toggling(_ habit: HabitType) -> DailyMutabaah {
        var copy = self
        switch habit {
        case .tahajud: copy.tahajud.toggle()
        case .matsurotPagi: copy.matsurotPagi.toggle()
        case .sedekahSubuh: copy.sedekahSubuh.toggle()
        case .dhuha: copy.dhuha.toggle()
        case .matsurotPetang: copy.matsurotPetang.toggle()
        }
        return copy
    }

    public func withNgajiPages(_ pages: Int) -> DailyMutabaah {
        var copy = self
        copy.ngajiPages = max(0, pages)
        return copy
    }

    public static func empty(date: Date) -> DailyMutabaah {
        DailyMutabaah(dateKey: MutabaahDate.dateKey(from: date))
    }

    public static func empty(dateKey: String) -> DailyMutabaah {
        DailyMutabaah(dateKey: dateKey)
    }
}

public struct HabitStat: Identifiable, Equatable, Sendable {
    public let id: String
    public let label: String
    public let completedDays: Int
    public let totalDays: Int

    public var completionRate: Double {
        guard totalDays > 0 else { return 0.0 }
        return min(max(Double(completedDays) / Double(totalDays), 0.0), 1.0)
    }

    public var completionPercent: Int {
        min(max(Int((completionRate * 100.0).rounded()), 0), 100)
    }
}

public struct WeeklySummary: Equatable, Sendable {
    public let weekStart: Date
    public let weekEnd: Date
    public let days: [DailyMutabaah]
    public let averagePercent: Int
    public let perfectDays: Int
    public let totalNgajiPages: Int
    public let habitStats: [HabitStat]
}

public struct YearMonthValue: Equatable, Sendable {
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
    public let perfectDays: Int
    public let totalNgajiPages: Int
    public let bestStreakInMonth: Int
    public let habitStats: [HabitStat]
}

/// Computes consecutive 100%-completed days ending at `today` (or yesterday if today is not yet complete).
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

/// Builds a weekly recap from `weekStart` (Monday through Sunday), averaging across non-future days.
public func buildWeeklySummary(
    weekStart: Date,
    entriesByKey: [String: DailyMutabaah],
    today: Date = Date()
) -> WeeklySummary {
    let start = MutabaahDate.startOfDay(weekStart)
    let todayKey = MutabaahDate.dateKey(from: today)

    let days: [DailyMutabaah] = (0..<7).map { offset in
        let date = MutabaahDate.addingDays(offset, to: start)
        let key = MutabaahDate.dateKey(from: date)
        return entriesByKey[key] ?? DailyMutabaah.empty(dateKey: key)
    }

    let elapsedDays = days.filter { $0.dateKey <= todayKey }
    let denominatorDays = elapsedDays.isEmpty ? days : elapsedDays
    let sumPercent = denominatorDays.reduce(0) { $0 + $1.progressPercent }
    let avgPercent = min(max(Int((Double(sumPercent) / Double(max(1, denominatorDays.count))).rounded()), 0), 100)
    let perfectDays = elapsedDays.filter { $0.isAllCompleted }.count
    let totalNgaji = days.reduce(0) { $0 + $1.safeNgajiPages }
    let habitTotal = max(1, elapsedDays.count)

    return WeeklySummary(
        weekStart: start,
        weekEnd: MutabaahDate.addingDays(6, to: start),
        days: days,
        averagePercent: avgPercent,
        perfectDays: perfectDays,
        totalNgajiPages: totalNgaji,
        habitStats: buildHabitStats(days: elapsedDays, totalDays: habitTotal)
    )
}

/// Builds a monthly recap for `yearMonth`, computing averages across elapsed days up to `today`.
public func buildMonthlySummary(
    yearMonth: YearMonthValue,
    entriesByKey: [String: DailyMutabaah],
    today: Date = Date()
) -> MonthlySummary {
    let totalMonthDays = yearMonth.numberOfDays
    let todayKey = MutabaahDate.dateKey(from: today)

    let days: [DailyMutabaah] = (1...totalMonthDays).map { day in
        let key = String(format: "%04d-%02d-%02d", yearMonth.year, yearMonth.month, day)
        return entriesByKey[key] ?? DailyMutabaah.empty(dateKey: key)
    }

    let elapsedDays = days.filter { $0.dateKey <= todayKey }
    let denominatorDays = elapsedDays.isEmpty ? days : elapsedDays
    let sumPercent = denominatorDays.reduce(0) { $0 + $1.progressPercent }
    let avgPercent = min(max(Int((Double(sumPercent) / Double(max(1, denominatorDays.count))).rounded()), 0), 100)
    let perfectDays = elapsedDays.filter { $0.isAllCompleted }.count
    let totalNgaji = days.reduce(0) { $0 + $1.safeNgajiPages }

    var bestStreak = 0
    var running = 0
    for entry in elapsedDays {
        if entry.isAllCompleted {
            running += 1
            if running > bestStreak { bestStreak = running }
        } else {
            running = 0
        }
    }

    let habitTotal = max(1, elapsedDays.count)
    return MonthlySummary(
        yearMonth: yearMonth,
        days: days,
        elapsedDaysCount: elapsedDays.count,
        averagePercent: avgPercent,
        perfectDays: perfectDays,
        totalNgajiPages: totalNgaji,
        bestStreakInMonth: bestStreak,
        habitStats: buildHabitStats(days: elapsedDays, totalDays: habitTotal)
    )
}

private func buildHabitStats(days: [DailyMutabaah], totalDays: Int) -> [HabitStat] {
    var stats = HabitType.allCases.map { habit in
        HabitStat(
            id: habit.rawValue,
            label: habit.label,
            completedDays: days.filter { $0.isDone(habit) }.count,
            totalDays: totalDays
        )
    }
    stats.append(
        HabitStat(
            id: "NGAJI",
            label: "Ngaji (≥\(NGAJI_TARGET_PAGES) hal)",
            completedDays: days.filter { $0.isNgajiDone }.count,
            totalDays: totalDays
        )
    )
    return stats
}
