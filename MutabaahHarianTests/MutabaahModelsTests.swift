import XCTest
@testable import MutabaahHarian

final class MutabaahModelsTests: XCTestCase {

    func testDailyProgressCountsDynamicCheckboxAndCounterHabits() {
        let key = "2026-12-19"
        let habits = [
            HabitItem(id: "h1", name: "Rawatib", type: .checkbox),
            HabitItem(id: "h2", name: "Dhuha", type: .checkbox),
            HabitItem(id: "h3", name: "Istighfar", type: .counter, targetValue: 100, unit: "kali")
        ]
        let empty = DailyMutabaah.empty(dateKey: key, habits: habits)
        XCTAssertEqual(empty.completedCount, 0)
        XCTAssertEqual(empty.progressPercent, 0)
        XCTAssertFalse(empty.isAllCompleted)

        let partial = empty
            .toggling(habits[0])
            .withValue(50, for: "h3")
        XCTAssertEqual(partial.completedCount, 1)
        XCTAssertFalse(partial.isDone(habits[2]))
        XCTAssertEqual(partial.progressPercent, 50)

        let full = partial
            .toggling(habits[1])
            .withValue(140, for: "h3")
        XCTAssertTrue(full.isDone(habits[2]))
        XCTAssertEqual(full.completedCount, 3)
        XCTAssertTrue(full.isAllCompleted)
        XCTAssertEqual(full.progressPercent, 100)

        let noHabits = DailyMutabaah.empty(dateKey: key, habits: [])
        XCTAssertEqual(noHabits.progressPercent, 0)
        XCTAssertFalse(noHabits.isAllCompleted)
    }

    func testCounterValuesClampAtZero() {
        let entry = DailyMutabaah.empty(dateKey: "2026-12-19", habits: defaultHabits())
            .withValue(-5, for: "ngaji")
        XCTAssertEqual(entry.value(for: "ngaji"), 0)
    }

    func testStreakCountsConsecutiveCompletedDays() throws {
        let today = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-19"))
        let pastKeys: Set<String> = ["2026-12-18", "2026-12-17", "2026-12-16"]
        XCTAssertEqual(calculateCurrentStreak(completedDateKeys: pastKeys, today: today), 3)

        var withToday = pastKeys
        withToday.insert("2026-12-19")
        XCTAssertEqual(calculateCurrentStreak(completedDateKeys: withToday, today: today), 4)

        let broken: Set<String> = ["2026-12-17", "2026-12-16"]
        XCTAssertEqual(calculateCurrentStreak(completedDateKeys: broken, today: today), 0)
    }

    func testWeeklySummaryAggregatesCounterAndPreviousDelta() throws {
        let habits = [
            HabitItem(id: "subuh", name: "Subuh Berjamaah", type: .checkbox),
            HabitItem(id: "ngaji", name: "Ngaji", type: .counter, targetValue: 20, unit: "hal")
        ]
        let today = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-17")) // Thursday
        let weekStart = MutabaahDate.startOfWeek(today)
        XCTAssertEqual(MutabaahDate.dateKey(from: weekStart), "2026-12-14")

        let monKey = MutabaahDate.dateKey(from: weekStart)
        let tueKey = MutabaahDate.dateKey(from: MutabaahDate.addingDays(1, to: weekStart))
        let prevKey = MutabaahDate.dateKey(from: MutabaahDate.addingWeeks(-1, to: weekStart))

        let entries: [String: DailyMutabaah] = [
            monKey: DailyMutabaah(dateKey: monKey, habits: habits, values: ["subuh": 1, "ngaji": 20]),
            tueKey: DailyMutabaah(dateKey: tueKey, habits: habits, values: ["subuh": 1, "ngaji": 10]),
            prevKey: DailyMutabaah(dateKey: prevKey, habits: habits, values: ["subuh": 1, "ngaji": 20])
        ]

        let summary = buildWeeklySummary(
            weekStart: weekStart,
            entriesByKey: entries,
            habits: habits,
            today: today,
            previousEntriesByKey: entries
        )

        XCTAssertEqual(summary.days.count, 7)
        XCTAssertEqual(summary.elapsedDaysCount, 4)
        XCTAssertEqual(summary.perfectDays, 1)
        XCTAssertEqual(summary.totalCheckoffs, 3)
        XCTAssertEqual(summary.counterStats.first?.totalValue, 30)
        XCTAssertEqual(summary.previousAveragePercent, 14)
    }

    func testYearlySummaryComputesBucketsQuartersAndBestMonth() throws {
        let habits = [
            HabitItem(id: "tahajud", name: "Tahajud", type: .checkbox),
            HabitItem(id: "ngaji", name: "Ngaji", type: .counter, targetValue: 10, unit: "hal")
        ]
        let today = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-04-15"))
        let full = ["tahajud": 1, "ngaji": 10]
        var entries: [String: DailyMutabaah] = [:]

        for day in 1...28 {
            let k = String(format: "2026-02-%02d", day)
            entries[k] = DailyMutabaah(dateKey: k, habits: habits, values: full)
        }
        for day in 1...5 {
            let k = String(format: "2026-03-%02d", day)
            entries[k] = DailyMutabaah(dateKey: k, habits: habits, values: full)
        }
        entries["2025-01-01"] = DailyMutabaah(dateKey: "2025-01-01", habits: habits, values: full)

        let summary = buildYearlySummary(
            year: 2026,
            entriesByKey: entries,
            habits: habits,
            today: today,
            previousEntriesByKey: entries
        )

        XCTAssertEqual(summary.monthlyBuckets.count, 12)
        XCTAssertEqual(summary.quarterStats.count, 4)
        XCTAssertEqual(summary.perfectDays, 33)
        XCTAssertEqual(summary.bestStreakInYear, 33)
        XCTAssertEqual(summary.bestMonth?.yearMonth, YearMonthValue(year: 2026, month: 2))
        XCTAssertTrue(summary.quarterStats[2].isFuture)
        XCTAssertFalse(summary.quarterStats[0].isFuture)
        XCTAssertEqual(summary.counterStats.first?.totalValue, 330)
        XCTAssertNotNil(summary.previousAveragePercent)
    }

    func testReportGradeBoundaries() {
        XCTAssertEqual(evaluateReportGrade(95).letter, "A")
        XCTAssertEqual(evaluateReportGrade(75).letter, "B+")
        XCTAssertEqual(evaluateReportGrade(60).letter, "B")
        XCTAssertEqual(evaluateReportGrade(40).letter, "C")
        XCTAssertEqual(evaluateReportGrade(12).letter, "D")
        XCTAssertEqual(evaluateReportGrade(0).letter, "-")
    }

    func testIndonesianDateFormattingMatchesExpectedStrings() throws {
        let date = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-18"))
        XCTAssertEqual(MutabaahDate.formatFullIndonesianDate(date), "Jumat, 18 Desember 2026")
        XCTAssertEqual(MutabaahDate.formatShortWidgetDate(date), "Jum, 18 Des")
        XCTAssertEqual(MutabaahDate.formatYearLabel(2026), "Tahun 2026")
    }
}
