import SwiftUI

struct YearlyView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    private var currentYearMonth: YearMonthValue { YearMonthValue.current() }
    private var canGoNext: Bool { viewModel.selectedYear < currentYearMonth.year }

    var body: some View {
        let summary = viewModel.yearlySummary
        let firstCounter = summary.counterStats.first
        let fourthValue: String = {
            guard let c = firstCounter else { return "\(summary.totalCheckoffs)" }
            let unit = c.unit.isEmpty ? "" : " \(c.unit)"
            return "\(c.totalValue)\(unit)"
        }()
        let fourthLabel: String = {
            guard let c = firstCounter else { return "Total Centang" }
            return c.habitId == "ngaji" ? MutabaahDate.formatJuzEstimate(c.totalValue) : c.label
        }()

        ScrollView {
            VStack(spacing: 12) {
                PeriodSelectorBar(
                    subtitle: summary.year == currentYearMonth.year ? "Tahun Ini" : "Rapot Tahunan",
                    title: MutabaahDate.formatYearLabel(summary.year),
                    canGoNext: canGoNext,
                    onPrevious: { viewModel.shiftYear(by: -1) },
                    onNext: { viewModel.shiftYear(by: 1) }
                )

                RapotHeroCard(
                    periodLabel: "Rapot \(summary.year)",
                    averagePercent: summary.averagePercent,
                    previousAveragePercent: summary.previousAveragePercent,
                    previousLabel: "\(summary.year - 1)",
                    detailText: "\(summary.perfectDays) hari tuntas dari \(summary.elapsedDaysCount) hari"
                )

                HStack {
                    OverviewStatItem(value: "\(summary.averagePercent)%", label: "Rata-rata")
                    OverviewStatItem(value: "\(summary.perfectDays)", label: "Hari Tuntas")
                    OverviewStatItem(value: "\(summary.bestStreakInYear) hr", label: "Rekor Streak")
                    OverviewStatItem(value: fourthValue, label: fourthLabel)
                }
                .padding(.vertical, 14)
                .padding(.horizontal, 8)
                .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
                .overlay(
                    RoundedRectangle(cornerRadius: 20)
                        .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
                )

                if let best = summary.bestMonth {
                    HStack(spacing: 10) {
                        Image(systemName: "trophy.fill")
                            .font(.system(size: 20))
                            .foregroundStyle(MutabaahPalette.goldAccent)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Bulan Terbaik: \(MutabaahDate.formatMonthYear(best.yearMonth))")
                                .font(.system(size: 13.5, weight: .bold))
                                .foregroundStyle(MutabaahPalette.inkPrimary)
                            Text("Rata-rata \(best.averagePercent)% • \(best.perfectDays) hari tuntas sempurna")
                                .font(.system(size: 12))
                                .foregroundStyle(MutabaahPalette.inkMuted)
                        }
                        Spacer()
                    }
                    .padding(14)
                    .background(MutabaahPalette.goldAccent.opacity(0.14), in: RoundedRectangle(cornerRadius: 16))
                    .overlay(
                        RoundedRectangle(cornerRadius: 16)
                            .stroke(MutabaahPalette.goldAccent.opacity(0.4), lineWidth: 1)
                    )
                }

                YearlyMonthlyBarChartCard(
                    buckets: summary.monthlyBuckets,
                    averagePercent: summary.averagePercent,
                    currentYearMonth: currentYearMonth,
                    onMonthClick: { ym in viewModel.openMonthInReport(ym) }
                )

                QuarterlyBreakdownCard(quarters: summary.quarterStats)

                HabitConsistencyChartCard(
                    habitStats: summary.habitStats,
                    title: "Konsistensi Tahunan per Amalan",
                    showInsights: true
                )

                DeveloperCreditFooter()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
    }
}
