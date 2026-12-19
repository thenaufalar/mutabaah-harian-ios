import Foundation

public enum MutabaahDate {
    public static var calendar: Calendar {
        var cal = Calendar(identifier: .gregorian)
        cal.firstWeekday = 2 // Monday
        return cal
    }

    // Apple weekday: 1 = Sunday, 2 = Monday ... 7 = Saturday
    private static let fullDays = [
        1: "Minggu",
        2: "Senin",
        3: "Selasa",
        4: "Rabu",
        5: "Kamis",
        6: "Jumat",
        7: "Sabtu"
    ]

    private static let shortDays = [
        1: "Min",
        2: "Sen",
        3: "Sel",
        4: "Rab",
        5: "Kam",
        6: "Jum",
        7: "Sab"
    ]

    private static let initialDays = [
        1: "M",
        2: "S",
        3: "S",
        4: "R",
        5: "K",
        6: "J",
        7: "S"
    ]

    private static let fullMonths = [
        "Januari", "Februari", "Maret", "April", "Mei", "Juni",
        "Juli", "Agustus", "September", "Oktober", "November", "Desember"
    ]

    private static let shortMonths = [
        "Jan", "Feb", "Mar", "Apr", "Mei", "Jun",
        "Jul", "Ags", "Sep", "Okt", "Nov", "Des"
    ]

    public static func startOfDay(_ date: Date) -> Date {
        calendar.startOfDay(for: date)
    }

    public static func dateKey(from date: Date) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        return String(format: "%04d-%02d-%02d", comps.year ?? 2026, comps.month ?? 1, comps.day ?? 1)
    }

    public static func date(fromKey key: String) -> Date? {
        let parts = key.split(separator: "-")
        guard parts.count == 3,
              let year = Int(parts[0]),
              let month = Int(parts[1]),
              let day = Int(parts[2]) else {
            return nil
        }
        var comps = DateComponents()
        comps.year = year
        comps.month = month
        comps.day = day
        return calendar.date(from: comps)
    }

    public static func addingDays(_ days: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: days, to: startOfDay(date)) ?? date
    }

    public static func addingWeeks(_ weeks: Int, to date: Date) -> Date {
        calendar.date(byAdding: .day, value: weeks * 7, to: startOfDay(date)) ?? date
    }

    public static func startOfWeek(_ date: Date) -> Date {
        let dayStart = startOfDay(date)
        let weekday = calendar.component(.weekday, from: dayStart)
        let daysFromMonday = (weekday - 2 + 7) % 7
        return addingDays(-daysFromMonday, to: dayStart)
    }

    /// Returns 0 for Monday through 6 for Sunday.
    public static func mondayZeroIndex(for date: Date) -> Int {
        let weekday = calendar.component(.weekday, from: date)
        return (weekday - 2 + 7) % 7
    }

    public static func dayFullName(_ date: Date) -> String {
        let weekday = calendar.component(.weekday, from: date)
        return fullDays[weekday] ?? ""
    }

    public static func dayShortName(_ date: Date) -> String {
        let weekday = calendar.component(.weekday, from: date)
        return shortDays[weekday] ?? ""
    }

    public static func dayInitial(_ date: Date) -> String {
        let weekday = calendar.component(.weekday, from: date)
        return initialDays[weekday] ?? ""
    }

    public static func monthFullName(_ month: Int) -> String {
        let idx = min(max(month - 1, 0), 11)
        return fullMonths[idx]
    }

    public static func monthShortName(_ month: Int) -> String {
        let idx = min(max(month - 1, 0), 11)
        return shortMonths[idx]
    }

    /// Example: "Jumat, 18 Desember 2026"
    public static func formatFullIndonesianDate(_ date: Date) -> String {
        let comps = calendar.dateComponents([.year, .month, .day], from: date)
        let dayName = dayFullName(date)
        let monthName = monthFullName(comps.month ?? 1)
        return "\(dayName), \(comps.day ?? 1) \(monthName) \(comps.year ?? 2026)"
    }

    /// Example: "Jum, 18 Des"
    public static func formatShortWidgetDate(_ date: Date) -> String {
        let comps = calendar.dateComponents([.month, .day], from: date)
        let dayName = dayShortName(date)
        let monthName = monthShortName(comps.month ?? 1)
        return "\(dayName), \(comps.day ?? 1) \(monthName)"
    }

    /// Example: "14 Des – 20 Des 2026"
    public static func formatWeekRange(start: Date, end: Date) -> String {
        let startComps = calendar.dateComponents([.year, .month, .day], from: start)
        let endComps = calendar.dateComponents([.year, .month, .day], from: end)
        let startMonth = monthShortName(startComps.month ?? 1)
        let endMonth = monthShortName(endComps.month ?? 1)
        let startYear = startComps.year ?? 2026
        let endYear = endComps.year ?? 2026

        if startYear == endYear {
            return "\(startComps.day ?? 1) \(startMonth) – \(endComps.day ?? 1) \(endMonth) \(endYear)"
        } else {
            return "\(startComps.day ?? 1) \(startMonth) \(startYear) – \(endComps.day ?? 1) \(endMonth) \(endYear)"
        }
    }

    /// Example: "Desember 2026"
    public static func formatMonthYear(_ yearMonth: YearMonthValue) -> String {
        "\(monthFullName(yearMonth.month)) \(yearMonth.year)"
    }

    /// Example: "Tahun 2026"
    public static func formatYearLabel(_ year: Int) -> String {
        "Tahun \(year)"
    }

    /// Example: "1.5 juz"
    public static func formatJuzEstimate(_ pages: Int) -> String {
        let juz = Double(max(0, pages)) / 20.0
        return String(format: "%.1f juz", locale: Locale(identifier: "en_US_POSIX"), juz)
    }
}
