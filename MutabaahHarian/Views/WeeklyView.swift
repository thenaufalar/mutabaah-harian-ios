import SwiftUI

struct WeeklyView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    private var today: Date { MutabaahDate.startOfDay(Date()) }
    private var todayKey: String { MutabaahDate.dateKey(from: today) }
    private var currentWeekStart: Date { MutabaahDate.startOfWeek(today) }
    private var canGoNext: Bool { viewModel.selectedWeekStart < currentWeekStart }

    var body: some View {
        let summary = viewModel.weeklySummary
        let firstCounter = summary.counterStats.first
        let thirdLabel = firstCounter?.label ?? "Total Centang"
        let thirdValue: String = {
            guard let c = firstCounter else { return "\(summary.totalCheckoffs)" }
            let unit = c.unit.isEmpty ? "" : " \(c.unit)"
            return "\(c.totalValue)\(unit)"
        }()
        let thirdCaption: String = {
            guard let c = firstCounter else { return "amalan tuntas" }
            return c.habitId == "ngaji" ? MutabaahDate.formatJuzEstimate(c.totalValue) : "\(c.completedDays)/\(c.totalDays) hr target"
        }()

        ScrollView {
            VStack(spacing: 12) {
                PeriodSelectorBar(
                    subtitle: summary.weekStart == currentWeekStart ? "Pekan Ini" : "Rapot Pekanan",
                    title: MutabaahDate.formatWeekRange(start: summary.weekStart, end: summary.weekEnd),
                    canGoNext: canGoNext,
                    onPrevious: { viewModel.shiftWeek(by: -1) },
                    onNext: { viewModel.shiftWeek(by: 1) }
                )

                RapotHeroCard(
                    periodLabel: "Pekanan",
                    averagePercent: summary.averagePercent,
                    previousAveragePercent: summary.previousAveragePercent,
                    previousLabel: "pekan lalu",
                    detailText: "\(summary.perfectDays)/\(max(1, summary.elapsedDaysCount)) hari tuntas (\(summary.totalHabitsCount) amalan)"
                )

                HStack(spacing: 10) {
                    MetricMiniCard(label: "Rata-rata", value: "\(summary.averagePercent)%", caption: "capaian pekan")
                    MetricMiniCard(label: "Hari Tuntas", value: "\(summary.perfectDays)/\(max(1, summary.elapsedDaysCount))", caption: "\(summary.totalHabitsCount)/\(summary.totalHabitsCount) amalan")
                    MetricMiniCard(label: thirdLabel, value: thirdValue, caption: thirdCaption)
                }

                DailyBarTrendChartCard(
                    days: summary.days,
                    todayKey: todayKey,
                    onDayClick: { date in viewModel.openDateInDaily(date) }
                )

                weeklyHabitMatrixCard(summary: summary)

                HabitConsistencyChartCard(
                    habitStats: summary.habitStats,
                    title: "Konsistensi Amalan Pekanan",
                    showInsights: true
                )

                DeveloperCreditFooter()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
    }

    private func weeklyHabitMatrixCard(summary: WeeklySummary) -> some View {
        let habits = summary.days.first?.habits ?? []
        let elapsedTotal = summary.days.filter { $0.dateKey <= todayKey }.count

        return VStack(alignment: .leading, spacing: 10) {
            Text("Rincian Amalan Pekanan")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(MutabaahPalette.inkPrimary)

            if habits.isEmpty {
                Text("Belum ada amalan aktif.")
                    .font(.system(size: 12))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            } else {
                HStack(spacing: 4) {
                    Text("Amalan")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                        .frame(maxWidth: .infinity, alignment: .leading)
                    ForEach(summary.days, id: \.dateKey) { day in
                        let initial = MutabaahDate.date(fromKey: day.dateKey).map { MutabaahDate.dayInitial($0) } ?? ""
                        let isToday = day.dateKey == todayKey
                        Text(initial)
                            .font(.system(size: 11, weight: isToday ? .heavy : .semibold))
                            .foregroundStyle(isToday ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                            .frame(width: 22)
                    }
                    Text("Total")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                        .frame(width: 36, alignment: .trailing)
                }

                Divider().overlay(MutabaahPalette.outlineSoft.opacity(0.6))

                ForEach(habits) { habit in
                    let doneDays = summary.days.filter { $0.dateKey <= todayKey && $0.isDone(habit) }.count
                    let label: String = {
                        if habit.type == .counter {
                            let unit = habit.displayUnit.isEmpty ? "" : " \(habit.displayUnit)"
                            return "\(habit.name) (\(habit.safeTarget)\(unit))"
                        }
                        return habit.name
                    }()

                    HStack(spacing: 4) {
                        Text(label)
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(MutabaahPalette.inkPrimary)
                            .lineLimit(1)
                            .frame(maxWidth: .infinity, alignment: .leading)

                        ForEach(summary.days, id: \.dateKey) { day in
                            let isFuture = day.dateKey > todayKey
                            let isDone = day.isDone(habit)
                            let isPartial = habit.type == .counter && day.value(for: habit.id) > 0 && !isDone
                            ZStack {
                                if isFuture {
                                    Circle()
                                        .fill(MutabaahPalette.outlineSoft)
                                        .frame(width: 6, height: 6)
                                } else if isDone {
                                    Circle()
                                        .fill(MutabaahPalette.emeraldPrimary)
                                        .frame(width: 19, height: 19)
                                    Image(systemName: "checkmark")
                                        .font(.system(size: 9, weight: .bold))
                                        .foregroundStyle(.white)
                                } else if isPartial {
                                    Circle()
                                        .fill(MutabaahPalette.goldAccent.opacity(0.25))
                                        .frame(width: 19, height: 19)
                                    Circle()
                                        .fill(MutabaahPalette.goldAccent)
                                        .frame(width: 7, height: 7)
                                } else {
                                    Circle()
                                        .fill(MutabaahPalette.mutedSurface)
                                        .frame(width: 17, height: 17)
                                }
                            }
                            .frame(width: 22)
                        }

                        Text("\(doneDays)/\(elapsedTotal)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(MutabaahPalette.emeraldPrimary)
                            .frame(width: 36, alignment: .trailing)
                    }
                    .padding(.vertical, 3)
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
}

struct PeriodSelectorBar: View {
    let subtitle: String
    let title: String
    let canGoNext: Bool
    let onPrevious: () -> Void
    let onNext: () -> Void

    var body: some View {
        HStack {
            Button(action: onPrevious) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .frame(width: 36, height: 36)
            }

            Spacer()

            VStack(spacing: 2) {
                Text(subtitle)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.emeraldPrimary)
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .lineLimit(1)
            }

            Spacer()

            Button(action: onNext) {
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(canGoNext ? MutabaahPalette.inkPrimary : MutabaahPalette.inkMuted.opacity(0.35))
                    .frame(width: 36, height: 36)
            }
            .disabled(!canGoNext)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }
}
