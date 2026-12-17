import XCTest
@testable import MutabaahHarian

final class MutabaahModelsTests: XCTestCase {

    func testDailyProgressCountsPartialAndFullNgajiAccurately() {
        let key = "2026-12-18"
        let empty = DailyMutabaah.empty(dateKey: key)
        XCTAssertEqual(empty.completedCount, 0)
        XCTAssertEqual(empty.progressPercent, 0)
        XCTAssertFalse(empty.isAllCompleted)

        // 3 boolean habits + 10/20 ngaji pages = (3 + 0.5) / 6 = 58.33% -> 58%
        let partial = empty
            .toggling(.tahajud)
            .toggling(.matsurotPagi)
            .toggling(.dhuha)
            .withNgajiPages(10)
        XCTAssertEqual(partial.completedCount, 3)
        XCTAssertFalse(partial.isNgajiDone)
        XCTAssertEqual(partial.progressPercent, 58)

        // Exceeding 20 pages caps progress at 100% and marks ngaji done
        let full = partial
            .toggling(.sedekahSubuh)
            .toggling(.matsurotPetang)
            .withNgajiPages(25)
        XCTAssertTrue(full.isNgajiDone)
        XCTAssertEqual(full.completedCount, 6)
        XCTAssertTrue(full.isAllCompleted)
        XCTAssertEqual(full.progressPercent, 100)
    }

    func testNgajiPagesClampAtZero() {
        let entry = DailyMutabaah.empty(dateKey: "2026-12-18").withNgajiPages(-5)
        XCTAssertEqual(entry.safeNgajiPages, 0)
    }

    func testStreakCountsConsecutiveCompletedDays() throws {
        let today = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-18"))
        let pastKeys: Set<String> = ["2026-12-17", "2026-12-16", "2026-12-15"]
        XCTAssertEqual(calculateCurrentStreak(completedDateKeys: pastKeys, today: today), 3)

        var withToday = pastKeys
        withToday.insert("2026-12-18")
        XCTAssertEqual(calculateCurrentStreak(completedDateKeys: withToday, today: today), 4)

        let broken: Set<String> = ["2026-12-16", "2026-12-15"]
        XCTAssertEqual(calculateCurrentStreak(completedDateKeys: broken, today: today), 0)
    }

    func testWeeklySummaryAggregatesElapsedDaysAndNgajiPages() throws {
        let today = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-17")) // Thursday
        let weekStart = MutabaahDate.startOfWeek(today)
        XCTAssertEqual(MutabaahDate.dateKey(from: weekStart), "2026-12-14")

        let mondayKey = MutabaahDate.dateKey(from: weekStart)
        let tuesdayKey = MutabaahDate.dateKey(from: MutabaahDate.addingDays(1, to: weekStart))

        let monday = DailyMutabaah(
            dateKey: mondayKey,
            tahajud: true,
            matsurotPagi: true,
            sedekahSubuh: true,
            dhuha: true,
            matsurotPetang: true,
            ngajiPages: NGAJI_TARGET_PAGES
        )
        let tuesday = DailyMutabaah(
            dateKey: tuesdayKey,
            tahajud: true,
            ngajiPages: 10
        )

        let summary = buildWeeklySummary(
            weekStart: weekStart,
            entriesByKey: [mondayKey: monday, tuesdayKey: tuesday],
            today: today
        )

        XCTAssertEqual(summary.days.count, 7)
        XCTAssertEqual(summary.perfectDays, 1)
        XCTAssertEqual(summary.totalNgajiPages, 30)
        XCTAssertEqual(summary.habitStats.count, 6)
    }

    func testMonthlySummaryCalculatesBestStreakAndHabitStats() throws {
        let month = YearMonthValue(year: 2026, month: 12)
        let today = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-05"))

        var entries: [String: DailyMutabaah] = [:]
        for day in 1...3 {
            let key = String(format: "2026-12-%02d", day)
            entries[key] = DailyMutabaah(
                dateKey: key,
                tahajud: true,
                matsurotPagi: true,
                sedekahSubuh: true,
                dhuha: true,
                matsurotPetang: true,
                ngajiPages: 20
            )
        }

        let summary = buildMonthlySummary(yearMonth: month, entriesByKey: entries, today: today)
        XCTAssertEqual(summary.days.count, 31)
        XCTAssertEqual(summary.elapsedDaysCount, 5)
        XCTAssertEqual(summary.perfectDays, 3)
        XCTAssertEqual(summary.bestStreakInMonth, 3)
        XCTAssertEqual(summary.totalNgajiPages, 60)
        XCTAssertEqual(summary.averagePercent, 60)
    }

    func testIndonesianDateFormattingMatchesExpectedStrings() throws {
        let date = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-18"))
        XCTAssertEqual(MutabaahDate.formatFullIndonesianDate(date), "Jumat, 18 Desember 2026")
        XCTAssertEqual(MutabaahDate.formatShortWidgetDate(date), "Jum, 18 Des")

        let start = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-14"))
        let end = try XCTUnwrap(MutabaahDate.date(fromKey: "2026-12-20"))
        XCTAssertEqual(MutabaahDate.formatWeekRange(start: start, end: end), "14 Des – 20 Des 2026")
    }
}
