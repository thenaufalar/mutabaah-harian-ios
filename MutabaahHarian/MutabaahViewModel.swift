import Combine
import Foundation

public enum MutabaahTab: Int, CaseIterable {
    case daily = 0
    case report = 1
    case habits = 2
}

public enum ReportPeriod: String, CaseIterable, Identifiable {
    case weekly = "Mingguan"
    case monthly = "Bulanan"
    case yearly = "Tahunan"

    public var id: String { rawValue }
}

@MainActor
public final class MutabaahViewModel: ObservableObject {
    @Published public var selectedTab: MutabaahTab = .daily
    @Published public var selectedReportPeriod: ReportPeriod = .weekly
    @Published public var selectedDate: Date
    @Published public var selectedWeekStart: Date
    @Published public var selectedMonth: YearMonthValue
    @Published public var selectedYear: Int

    @Published public private(set) var activeHabits: [HabitItem]
    @Published public private(set) var dailyEntry: DailyMutabaah
    @Published public private(set) var currentStreak: Int = 0
    @Published public private(set) var weeklySummary: WeeklySummary
    @Published public private(set) var monthlySummary: MonthlySummary
    @Published public private(set) var yearlySummary: YearlySummary

    private let store: MutabaahStore
    private var cancellable: AnyCancellable?

    public init(store: MutabaahStore = .shared) {
        self.store = store
        let today = MutabaahDate.startOfDay(Date())
        let weekStart = MutabaahDate.startOfWeek(today)
        let currentMonth = YearMonthValue.current(for: today)
        let habits = store.activeHabits()

        self.selectedDate = today
        self.selectedWeekStart = weekStart
        self.selectedMonth = currentMonth
        self.selectedYear = currentMonth.year
        self.activeHabits = habits
        self.dailyEntry = store.entry(for: today)
        self.weeklySummary = buildWeeklySummary(weekStart: weekStart, entriesByKey: [:], habits: habits, today: today)
        self.monthlySummary = buildMonthlySummary(yearMonth: currentMonth, entriesByKey: [:], habits: habits, today: today)
        self.yearlySummary = buildYearlySummary(year: currentMonth.year, entriesByKey: [:], habits: habits, today: today)

        cancellable = NotificationCenter.default
            .publisher(for: .mutabaahDidChange)
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.reloadAll()
            }

        reloadAll()
    }

    public func selectDate(_ date: Date) {
        let today = MutabaahDate.startOfDay(Date())
        let candidate = MutabaahDate.startOfDay(date)
        selectedDate = candidate > today ? today : candidate
        reloadAll()
    }

    public func openDateInDaily(_ date: Date) {
        selectDate(date)
        selectedTab = .daily
    }

    public func openMonthInReport(_ yearMonth: YearMonthValue) {
        let currentMonth = YearMonthValue.current(for: Date())
        selectedMonth = yearMonth.isAfter(currentMonth) ? currentMonth : yearMonth
        selectedReportPeriod = .monthly
        selectedTab = .report
        reloadAll()
    }

    public func shiftDate(by days: Int) {
        selectDate(MutabaahDate.addingDays(days, to: selectedDate))
    }

    public func shiftWeek(by weeks: Int) {
        let currentWeekStart = MutabaahDate.startOfWeek(Date())
        let candidate = MutabaahDate.addingWeeks(weeks, to: selectedWeekStart)
        selectedWeekStart = candidate > currentWeekStart ? currentWeekStart : candidate
        reloadAll()
    }

    public func shiftMonth(by months: Int) {
        let currentMonth = YearMonthValue.current(for: Date())
        let candidate = selectedMonth.addingMonths(months)
        selectedMonth = candidate.isAfter(currentMonth) ? currentMonth : candidate
        reloadAll()
    }

    public func shiftYear(by years: Int) {
        let currentYear = YearMonthValue.current(for: Date()).year
        selectedYear = min(selectedYear + years, currentYear)
        reloadAll()
    }

    public func toggleHabit(id: String) {
        store.toggleHabit(date: selectedDate, habitId: id)
    }

    public func adjustHabitValue(id: String, by delta: Int) {
        store.adjustHabitValue(date: selectedDate, habitId: id, delta: delta)
    }

    public func setHabitValue(id: String, value: Int) {
        store.setHabitValue(date: selectedDate, habitId: id, value: value)
    }

    public func addHabit(
        name: String,
        subtitle: String,
        type: HabitTrackingType,
        targetValue: Int,
        unit: String,
        iconKey: String
    ) {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        store.addHabit(
            name: name,
            subtitle: subtitle,
            type: type,
            targetValue: targetValue,
            unit: unit,
            iconKey: iconKey
        )
    }

    public func updateHabit(_ habit: HabitItem) {
        store.updateHabit(habit)
    }

    public func deleteHabit(id: String) {
        store.deleteHabit(id: id)
    }

    public func moveHabitUp(id: String) {
        store.moveHabit(id: id, direction: -1)
    }

    public func moveHabitDown(id: String) {
        store.moveHabit(id: id, direction: 1)
    }

    public func resetHabitsToDefault() {
        store.resetHabitsToDefault()
    }

    public func refresh() {
        reloadAll()
    }

    private func reloadAll() {
        let today = MutabaahDate.startOfDay(Date())
        let habits = store.activeHabits()
        let entriesMap = store.entriesMap()

        activeHabits = habits

        let key = MutabaahDate.dateKey(from: selectedDate)
        dailyEntry = entriesMap[key] ?? DailyMutabaah.empty(dateKey: key, habits: habits)

        let completedKeys = store.completedDateKeys(upTo: today)
        currentStreak = calculateCurrentStreak(completedDateKeys: completedKeys, today: today)

        weeklySummary = buildWeeklySummary(
            weekStart: selectedWeekStart,
            entriesByKey: entriesMap,
            habits: habits,
            today: today,
            previousEntriesByKey: entriesMap
        )
        monthlySummary = buildMonthlySummary(
            yearMonth: selectedMonth,
            entriesByKey: entriesMap,
            habits: habits,
            today: today,
            previousEntriesByKey: entriesMap
        )
        yearlySummary = buildYearlySummary(
            year: selectedYear,
            entriesByKey: entriesMap,
            habits: habits,
            today: today,
            previousEntriesByKey: entriesMap
        )
    }
}
