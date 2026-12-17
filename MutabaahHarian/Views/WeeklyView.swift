import SwiftUI

struct WeeklyView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    private var today: Date {
        MutabaahDate.startOfDay(Date())
    }

    private var todayKey: String {
        MutabaahDate.dateKey(from: today)
    }

    private var currentWeekStart: Date {
        MutabaahDate.startOfWeek(today)
    }

    private var canGoNext: Bool {
        viewModel.weeklySummary.weekStart < currentWeekStart
    }

    var body: some View {
        let summary = viewModel.weeklySummary

        ScrollView {
            VStack(spacing: 14) {
                PeriodSelectorBar(
                    subtitle: summary.weekStart == currentWeekStart ? "Pekan Ini" : "Rekap Pekanan",
                    title: MutabaahDate.formatWeekRange(start: summary.weekStart, end: summary.weekEnd),
                    canGoNext: canGoNext,
                    onPrevious: { viewModel.shiftWeek(by: -1) },
                    onNext: { viewModel.shiftWeek(by: 1) }
                )

                HStack(spacing: 10) {
                    MetricMiniCard(
                        label: "Rata-rata",
                        value: "\(summary.averagePercent)%",
                        caption: "capaian pekan"
                    )
                    MetricMiniCard(
                        label: "Hari Tuntas",
                        value: "\(summary.perfectDays)/7",
                        caption: "6/6 amalan"
                    )
                    MetricMiniCard(
                        label: "Total Ngaji",
                        value: "\(summary.totalNgajiPages) hal",
                        caption: MutabaahDate.formatJuzEstimate(summary.totalNgajiPages)
                    )
                }

                weeklyBarChartCard(summary: summary)
                weeklyHabitMatrixCard(summary: summary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
        .navigationTitle("Rekap Mingguan")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func weeklyBarChartCard(summary: WeeklySummary) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Grafik Progress Harian")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                Text("Ketuk hari untuk membuka catatan tanggal tersebut")
                    .font(.system(size: 12))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            }

            HStack(alignment: .bottom, spacing: 8) {
                ForEach(summary.days, id: \.dateKey) { day in
                    let dayDate = MutabaahDate.date(fromKey: day.dateKey) ?? today
                    let isFuture = day.dateKey > todayKey
                    let isToday = day.dateKey == todayKey
                    let barFraction = isFuture ? 0.0 : max(day.progressFraction, 0.04)
                    let barColor: Color = {
                        if isFuture { return MutabaahPalette.mutedSurface }
                        if day.isAllCompleted { return MutabaahPalette.emeraldPrimary }
                        if day.progressPercent >= 50 { return MutabaahPalette.emeraldPrimary.opacity(0.72) }
                        if day.progressPercent > 0 { return MutabaahPalette.goldAccent }
                        return MutabaahPalette.mutedSurface
                    }()

                    Button {
                        if !isFuture {
                            viewModel.openDateInDaily(dayDate)
                        }
                    } label: {
                        VStack(spacing: 6) {
                            Text(isFuture ? "-" : "\(day.progressPercent)%")
                                .font(.system(size: 10, weight: isToday ? .bold : .medium))
                                .foregroundStyle(isToday ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)

                            ZStack(alignment: .bottom) {
                                RoundedRectangle(cornerRadius: 8)
                                    .fill(MutabaahPalette.mutedSurface.opacity(0.7))
                                    .frame(width: 24, height: 86)

                                if !isFuture {
                                    RoundedRectangle(cornerRadius: 8)
                                        .fill(barColor)
                                        .frame(width: 24, height: max(4, 86 * barFraction))
                                }
                            }

                            Text(MutabaahDate.dayShortName(dayDate))
                                .font(.system(size: 11, weight: isToday ? .heavy : .medium))
                                .foregroundStyle(isToday ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkPrimary)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                    .disabled(isFuture)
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

    private func weeklyHabitMatrixCard(summary: WeeklySummary) -> some View {
        let elapsedTotal = max(1, summary.days.filter { $0.dateKey <= todayKey }.count)

        return VStack(alignment: .leading, spacing: 10) {
            Text("Rincian Amalan Pekanan")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(MutabaahPalette.inkPrimary)

            HStack {
                Text("Amalan")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.inkMuted)
                    .frame(maxWidth: .infinity, alignment: .leading)

                ForEach(summary.days, id: \.dateKey) { day in
                    let dayDate = MutabaahDate.date(fromKey: day.dateKey) ?? today
                    let isToday = day.dateKey == todayKey
                    Text(MutabaahDate.dayInitial(dayDate))
                        .font(.system(size: 11, weight: isToday ? .heavy : .semibold))
                        .foregroundStyle(isToday ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                        .frame(width: 24)
                }

                Text("Total")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.inkMuted)
                    .frame(width: 40, alignment: .trailing)
            }

            Divider()

            ForEach(HabitType.allCases) { habit in
                let doneCount = summary.days.filter { $0.dateKey <= todayKey && $0.isDone(habit) }.count
                habitMatrixRow(
                    label: habit.shortLabel,
                    states: summary.days.map { day in
                        if day.dateKey > todayKey { return .future }
                        return day.isDone(habit) ? .done : .missed
                    },
                    totalLabel: "\(doneCount)/\(elapsedTotal)"
                )
            }

            let ngajiDoneCount = summary.days.filter { $0.dateKey <= todayKey && $0.isNgajiDone }.count
            habitMatrixRow(
                label: "Ngaji (20 hal)",
                states: summary.days.map { day in
                    if day.dateKey > todayKey { return .future }
                    if day.isNgajiDone { return .done }
                    if day.safeNgajiPages > 0 { return .partial }
                    return .missed
                },
                totalLabel: "\(ngajiDoneCount)/\(elapsedTotal)"
            )
        }
        .padding(16)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private func habitMatrixRow(label: String, states: [MatrixCellState], totalLabel: String) -> some View {
        HStack {
            Text(label)
                .font(.system(size: 12, weight: .medium))
                .foregroundStyle(MutabaahPalette.inkPrimary)
                .lineLimit(1)
                .frame(maxWidth: .infinity, alignment: .leading)

            ForEach(Array(states.enumerated()), id: \.offset) { _, state in
                Group {
                    switch state {
                    case .done:
                        ZStack {
                            Circle()
                                .fill(MutabaahPalette.emeraldPrimary)
                                .frame(width: 20, height: 20)
                            Image(systemName: "checkmark")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(.white)
                        }
                    case .partial:
                        ZStack {
                            Circle()
                                .fill(MutabaahPalette.goldAccent.opacity(0.25))
                                .frame(width: 20, height: 20)
                            Circle()
                                .fill(MutabaahPalette.goldAccent)
                                .frame(width: 8, height: 8)
                        }
                    case .missed:
                        Circle()
                            .fill(MutabaahPalette.mutedSurface)
                            .frame(width: 18, height: 18)
                    case .future:
                        Circle()
                            .fill(MutabaahPalette.outlineSoft)
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(width: 24, height: 22)
            }

            Text(totalLabel)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
                .frame(width: 40, alignment: .trailing)
        }
        .padding(.vertical, 3)
    }
}

private enum MatrixCellState {
    case done
    case partial
    case missed
    case future
}

struct PeriodSelectorBar: View {
    let subtitle: String
    let title: String
    let canGoNext: Bool
    let onPrevious: () -> Unit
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

private struct MetricMiniCard: View {
    let label: String
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(MutabaahPalette.inkMuted)
            Text(value)
                .font(.system(size: 19, weight: .heavy))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
            Text(caption)
                .font(.system(size: 10))
                .foregroundStyle(MutabaahPalette.inkMuted)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(12)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }
}
