import SwiftUI

struct MonthlyView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    @State private var inspectedDateKey: String = MutabaahDate.dateKey(from: Date())

    private var todayKey: String { MutabaahDate.dateKey(from: Date()) }
    private var currentMonth: YearMonthValue { YearMonthValue.current() }
    private var canGoNext: Bool { viewModel.selectedMonth.isBefore(currentMonth) }

    var body: some View {
        let summary = viewModel.monthlySummary
        let habits = summary.days.first?.habits ?? viewModel.activeHabits
        let inspectedEntry = summary.days.first(where: { $0.dateKey == inspectedDateKey })
            ?? DailyMutabaah.empty(dateKey: inspectedDateKey, habits: habits)

        ScrollView {
            VStack(spacing: 12) {
                PeriodSelectorBar(
                    subtitle: summary.yearMonth == currentMonth ? "Bulan Ini" : "Rapot Bulanan",
                    title: MutabaahDate.formatMonthYear(summary.yearMonth),
                    canGoNext: canGoNext,
                    onPrevious: { viewModel.shiftMonth(by: -1) },
                    onNext: { viewModel.shiftMonth(by: 1) }
                )

                RapotHeroCard(
                    periodLabel: "Bulanan",
                    averagePercent: summary.averagePercent,
                    previousAveragePercent: summary.previousAveragePercent,
                    previousLabel: "bulan lalu",
                    detailText: "\(summary.perfectDays)/\(max(1, summary.elapsedDaysCount)) hari tuntas • rekor \(summary.bestStreakInMonth) hr"
                )

                overviewCard(summary: summary)

                MonthlyTrendAreaChartCard(
                    days: summary.days,
                    todayKey: todayKey,
                    selectedDateKey: inspectedDateKey
                )

                calendarHeatmapCard(summary: summary)

                selectedDayDetailCard(entry: inspectedEntry)

                HabitConsistencyChartCard(
                    habitStats: summary.habitStats,
                    title: "Konsistensi Bulanan per Amalan",
                    showInsights: true
                )

                DeveloperCreditFooter()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
        .onChange(of: viewModel.selectedMonth) { _, newMonth in
            if newMonth == currentMonth {
                inspectedDateKey = todayKey
            } else {
                inspectedDateKey = String(format: "%04d-%02d-01", newMonth.year, newMonth.month)
            }
        }
    }

    private func overviewCard(summary: MonthlySummary) -> some View {
        let firstCounter = summary.counterStats.first
        let thirdValue: String = {
            guard let c = firstCounter else { return "\(summary.totalCheckoffs)" }
            let unit = c.unit.isEmpty ? "" : " \(c.unit)"
            return "\(c.totalValue)\(unit)"
        }()
        let thirdLabel: String = {
            guard let c = firstCounter else { return "Total Centang" }
            return c.habitId == "ngaji" ? MutabaahDate.formatJuzEstimate(c.totalValue) : c.label
        }()

        return HStack {
            OverviewStatItem(value: "\(summary.averagePercent)%", label: "Rata-rata")
            OverviewStatItem(value: "\(summary.perfectDays)/\(max(1, summary.elapsedDaysCount))", label: "Hari Tuntas")
            OverviewStatItem(value: thirdValue, label: thirdLabel)
            OverviewStatItem(value: "\(summary.bestStreakInMonth) hr", label: "Rekor Streak")
        }
        .padding(.vertical, 14)
        .padding(.horizontal, 8)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private func calendarHeatmapCard(summary: MonthlySummary) -> some View {
        let dayHeaders = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"]
        let leadingBlanks = summary.yearMonth.firstDayDate.map { MutabaahDate.mondayZeroIndex(for: $0) } ?? 0
        let totalCells = leadingBlanks + summary.days.count
        let rows = (totalCells + 6) / 7

        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Kalender Heatmap")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                Text("Ketuk tanggal untuk melihat rincian amalan")
                    .font(.system(size: 12))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            }

            HStack(spacing: 6) {
                ForEach(dayHeaders, id: \.self) { header in
                    Text(header)
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                        .frame(maxWidth: .infinity)
                }
            }

            VStack(spacing: 6) {
                ForEach(0..<rows, id: \.self) { row in
                    HStack(spacing: 6) {
                        ForEach(0..<7, id: \.self) { col in
                            let idx = row * 7 + col - leadingBlanks
                            if idx >= 0 && idx < summary.days.count {
                                let entry = summary.days[idx]
                                let isFuture = entry.dateKey > todayKey
                                let isSelected = entry.dateKey == inspectedDateKey
                                let dayNum = idx + 1

                                Button {
                                    inspectedDateKey = entry.dateKey
                                } label: {
                                    Text("\(dayNum)")
                                        .font(.system(size: 12, weight: (isSelected || entry.dateKey == todayKey) ? .heavy : .semibold))
                                        .foregroundStyle(isFuture ? MutabaahPalette.inkMuted.opacity(0.45) : (entry.progressPercent >= 75 ? .white : MutabaahPalette.inkPrimary))
                                        .frame(maxWidth: .infinity)
                                        .aspectRatio(1, contentMode: .fit)
                                        .background(heatmapColor(entry: entry, isFuture: isFuture), in: RoundedRectangle(cornerRadius: 10))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(isSelected ? MutabaahPalette.emeraldDark : Color.clear, lineWidth: 2)
                                        )
                                }
                                .buttonStyle(.plain)
                                .disabled(isFuture)
                            } else {
                                Color.clear
                                    .frame(maxWidth: .infinity)
                                    .aspectRatio(1, contentMode: .fit)
                            }
                        }
                    }
                }
            }
        }
        .padding(16)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private func selectedDayDetailCard(entry: DailyMutabaah) -> some View {
        let formattedDate = MutabaahDate.date(fromKey: entry.dateKey).map { MutabaahDate.formatFullIndonesianDate($0) } ?? entry.dateKey
        let columns = [GridItem(.flexible(), spacing: 8), GridItem(.flexible(), spacing: 8)]

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(formattedDate)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Text("\(entry.completedCount)/\(entry.totalItems) amalan • \(entry.progressPercent)%")
                        .font(.system(size: 12))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }
                Spacer()
                Button("Edit") {
                    if let d = MutabaahDate.date(fromKey: entry.dateKey) {
                        viewModel.openDateInDaily(d)
                    }
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
            }

            LazyVGrid(columns: columns, spacing: 8) {
                ForEach(entry.habits) { habit in
                    let done = entry.isDone(habit)
                    let label: String = {
                        if habit.type == .counter {
                            let unit = habit.displayUnit.isEmpty ? "" : " \(habit.displayUnit)"
                            return "\(habit.name) (\(entry.value(for: habit.id))/\(habit.safeTarget)\(unit))"
                        }
                        return habit.name
                    }()
                    HStack(spacing: 7) {
                        Circle()
                            .fill(done ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted.opacity(0.4))
                            .frame(width: 8, height: 8)
                        Text(label)
                            .font(.system(size: 11.5, weight: done ? .semibold : .regular))
                            .foregroundStyle(MutabaahPalette.inkPrimary)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(done ? MutabaahPalette.doneContainer : MutabaahPalette.mutedSurface, in: RoundedRectangle(cornerRadius: 10))
                }
            }
        }
        .padding(16)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private func heatmapColor(entry: DailyMutabaah, isFuture: Bool) -> Color {
        if isFuture { return MutabaahPalette.mutedSurface.opacity(0.45) }
        if entry.isAllCompleted { return MutabaahPalette.emeraldPrimary }
        if entry.progressPercent >= 75 { return MutabaahPalette.emeraldPrimary.opacity(0.75) }
        if entry.progressPercent >= 40 { return MutabaahPalette.doneContainer }
        if entry.progressPercent > 0 { return MutabaahPalette.goldAccent.opacity(0.35) }
        return MutabaahPalette.mutedSurface
    }
}

struct OverviewStatItem: View {
    let value: String
    let label: String

    var body: some View {
        VStack(spacing: 2) {
            Text(value)
                .font(.system(size: 15, weight: .heavy))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(label)
                .font(.system(size: 10))
                .foregroundStyle(MutabaahPalette.inkMuted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity)
    }
}
