import Combine
import Foundation

public enum MutabaahTab: Int, CaseIterable {
    case daily = 0
    case weekly = 1
    case monthly = 2
}

@MainActor
public final class MutabaahViewModel: ObservableObject {
    @Published public var selectedTab: MutabaahTab = .daily
    @Published public var selectedDate: Date
    @Published public var selectedWeekStart: Date
    @Published public var selectedMonth: YearMonthValue

    @Published public private(set) var dailyEntry: DailyMutabaah
    @Published public private(set) var currentStreak: Int = 0
    @Published public private(set) var weeklySummary: WeeklySummary
    @Published public private(set) var monthlySummary: MonthlySummary

    private let store: MutabaahStore
    private var cancellable: AnyCancellable?

    public init(store: MutabaahStore = .shared) {
        self.store = store
        let today = MutabaahDate.startOfDay(Date())
        let weekStart = MutabaahDate.startOfWeek(today)
        let currentMonth = YearMonthValue.current(for: today)

        self.selectedDate = today
        self.selectedWeekStart = weekStart
        self.selectedMonth = currentMonth
        self.dailyEntry = store.entry(for: today)
        self.weeklySummary = buildWeeklySummary(weekStart: weekStart, entriesByKey: [:])
        self.monthlySummary = buildMonthlySummary(yearMonth: currentMonth, entriesByKey: [:])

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

    public func toggleHabit(_ habit: HabitType) {
        store.toggleHabit(date: selectedDate, habit: habit)
    }

    public func adjustNgaji(by delta: Int) {
        store.adjustNgaji(date: selectedDate, delta: delta)
    }

    public func setNgajiPages(_ pages: Int) {
        store.setNgajiPages(date: selectedDate, pages: pages)
    }

    public func refresh() {
        reloadAll()
    }

    private func reloadAll() {
        let today = MutabaahDate.startOfDay(Date())
        let entriesMap = store.entriesMap()

        let key = MutabaahDate.dateKey(from: selectedDate)
        dailyEntry = entriesMap[key] ?? DailyMutabaah.empty(dateKey: key)

        let completedKeys = store.completedDateKeys(upTo: today)
        currentStreak = calculateCurrentStreak(completedDateKeys: completedKeys, today: today)
        weeklySummary = buildWeeklySummary(
            weekStart: selectedWeekStart,
            entriesByKey: entriesMap,
            today: today
        )
        monthlySummary = buildMonthlySummary(
            yearMonth: selectedMonth,
            entriesByKey: entriesMap,
            today: today
        )
    }
}
