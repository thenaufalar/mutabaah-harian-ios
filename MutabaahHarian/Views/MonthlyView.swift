import SwiftUI

struct MonthlyView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    @State private var inspectedDateKey: String = MutabaahDate.dateKey(from: Date())

    private var today: Date {
        MutabaahDate.startOfDay(Date())
    }

    private var todayKey: String {
        MutabaahDate.dateKey(from: today)
    }

    private var currentMonth: YearMonthValue {
        YearMonthValue.current(for: today)
    }

    private var canGoNext: Bool {
        viewModel.monthlySummary.yearMonth.isBefore(currentMonth)
    }

    var body: some View {
        let summary = viewModel.monthlySummary
        let inspectedEntry = summary.days.first(where: { $0.dateKey == inspectedDateKey })
            ?? DailyMutabaah.empty(dateKey: inspectedDateKey)

        ScrollView {
            VStack(spacing: 14) {
                PeriodSelectorBar(
                    subtitle: summary.yearMonth == currentMonth ? "Bulan Ini" : "Rekap Bulanan",
                    title: MutabaahDate.formatMonthYear(summary.yearMonth),
                    canGoNext: canGoNext,
                    onPrevious: { viewModel.shiftMonth(by: -1) },
                    onNext: { viewModel.shiftMonth(by: 1) }
                )

                monthlyOverviewCard(summary: summary)
                monthlyCalendarHeatmapCard(summary: summary)
                selectedDayDetailCard(entry: inspectedEntry)
                monthlyConsistencyCard(habitStats: summary.habitStats)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
        .navigationTitle("Rekap Bulanan")
        .navigationBarTitleDisplayMode(.inline)
        .onChange(of: summary.yearMonth) { _, newMonth in
            if newMonth == currentMonth {
                inspectedDateKey = todayKey
            } else if let first = newMonth.firstDayDate {
                inspectedDateKey = MutabaahDate.dateKey(from: first)
            }
        }
    }

    private func monthlyOverviewCard(summary: MonthlySummary) -> some View {
        HStack {
            overviewStat(value: "\(summary.averagePercent)%", label: "Rata-rata")
            overviewStat(
                value: "\(summary.perfectDays)/\(max(1, summary.elapsedDaysCount))",
                label: "Hari Tuntas"
            )
            overviewStat(
                value: "\(summary.totalNgajiPages) hal",
                label: MutabaahDate.formatJuzEstimate(summary.totalNgajiPages)
            )
            overviewStat(value: "\(summary.bestStreakInMonth) hr", label: "Rekor Streak")
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 14)
        .frame(maxWidth: .infinity)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private func overviewStat(value: String, label: String) -> some View {
        VStack(spacing: 3) {
            Text(value)
                .font(.system(size: 16, weight: .heavy))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
            Text(label)
                .font(.system(size: 11))
                .foregroundStyle(MutabaahPalette.inkMuted)
        }
        .frame(maxWidth: .infinity)
    }

    private func monthlyCalendarHeatmapCard(summary: MonthlySummary) -> some View {
        let firstDay = summary.yearMonth.firstDayDate ?? today
        let leadingBlanks = MutabaahDate.mondayZeroIndex(for: firstDay)
        let totalCells = leadingBlanks + summary.days.count
        let rows = (totalCells + 6) / 7
        let dayHeaders = ["Sen", "Sel", "Rab", "Kam", "Jum", "Sab", "Min"]

        return VStack(alignment: .leading, spacing: 10) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Kalender Mutabaah")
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
                            let index = row * 7 + col - leadingBlanks
                            if index >= 0 && index < summary.days.count {
                                let entry = summary.days[index]
                                let isFuture = entry.dateKey > todayKey
                                let isSelected = entry.dateKey == inspectedDateKey
                                let dayNum = index + 1

                                Button {
                                    if !isFuture {
                                        inspectedDateKey = entry.dateKey
                                    }
                                } label: {
                                    Text("\(dayNum)")
                                        .font(.system(size: 12, weight: (entry.dateKey == todayKey || isSelected) ? .heavy : .semibold))
                                        .foregroundStyle(heatmapTextColor(entry: entry, isFuture: isFuture))
                                        .frame(maxWidth: .infinity)
                                        .aspectRatio(1, contentMode: .fit)
                                        .background(
                                            heatmapColor(entry: entry, isFuture: isFuture),
                                            in: RoundedRectangle(cornerRadius: 10)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 10)
                                                .stroke(
                                                    isSelected ? MutabaahPalette.emeraldDark : Color.clear,
                                                    lineWidth: 2
                                                )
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

            HStack(spacing: 4) {
                Spacer()
                Text("Kurang")
                    .font(.system(size: 10))
                    .foregroundStyle(MutabaahPalette.inkMuted)
                legendSquare(MutabaahPalette.mutedSurface)
                legendSquare(MutabaahPalette.goldAccent.opacity(0.35))
                legendSquare(MutabaahPalette.mintSoft)
                legendSquare(MutabaahPalette.emeraldPrimary.opacity(0.75))
                legendSquare(MutabaahPalette.emeraldPrimary)
                Text("Tuntas")
                    .font(.system(size: 10))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            }
            .padding(.top, 2)
        }
        .padding(16)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private func legendSquare(_ color: Color) -> some View {
        RoundedRectangle(cornerRadius: 3)
            .fill(color)
            .frame(width: 12, height: 12)
    }

    private func selectedDayDetailCard(entry: DailyMutabaah) -> some View {
        let entryDate = MutabaahDate.date(fromKey: entry.dateKey) ?? today
        let items: [(String, Bool)] = [
            (HabitType.tahajud.label, entry.tahajud),
            (HabitType.matsurotPagi.label, entry.matsurotPagi),
            (HabitType.sedekahSubuh.label, entry.sedekahSubuh),
            (HabitType.dhuha.label, entry.dhuha),
            (HabitType.matsurotPetang.label, entry.matsurotPetang),
            ("Ngaji (\(entry.safeNgajiPages)/\(NGAJI_TARGET_PAGES) hal)", entry.isNgajiDone)
        ]

        return VStack(alignment: .leading, spacing: 10) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text(MutabaahDate.formatFullIndonesianDate(entryDate))
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Text("\(entry.completedCount)/\(TOTAL_DAILY_ITEMS) amalan • \(entry.progressPercent)% • Ngaji \(entry.safeNgajiPages)/\(NGAJI_TARGET_PAGES) hal")
                        .font(.system(size: 12))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }
                Spacer()
                Button("Edit") {
                    viewModel.openDateInDaily(entryDate)
                }
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
            }

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                ForEach(items, id: \.0) { label, done in
                    HStack(spacing: 8) {
                        Circle()
                            .fill(done ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted.opacity(0.4))
                            .frame(width: 8, height: 8)
                        Text(label)
                            .font(.system(size: 12, weight: done ? .semibold : .regular))
                            .foregroundStyle(MutabaahPalette.inkPrimary)
                            .lineLimit(1)
                        Spacer(minLength: 0)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(
                        done ? MutabaahPalette.doneContainer : MutabaahPalette.mutedSurface.opacity(0.6),
                        in: RoundedRectangle(cornerRadius: 10)
                    )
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

    private func monthlyConsistencyCard(habitStats: [HabitStat]) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Konsistensi per Amalan")
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(MutabaahPalette.inkPrimary)

            ForEach(habitStats) { stat in
                VStack(alignment: .leading, spacing: 5) {
                    HStack {
                        Text(stat.label)
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(MutabaahPalette.inkPrimary)
                        Spacer()
                        Text("\(stat.completedDays)/\(stat.totalDays) hari (\(stat.completionPercent)%)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundStyle(MutabaahPalette.emeraldPrimary)
                    }

                    GeometryReader { geo in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(MutabaahPalette.mutedSurface)
                            Capsule()
                                .fill(MutabaahPalette.emeraldPrimary)
                                .frame(width: max(0, geo.size.width * stat.completionRate))
                        }
                    }
                    .frame(height: 8)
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
        let percent = entry.progressPercent
        if entry.isAllCompleted { return MutabaahPalette.emeraldPrimary }
        if percent >= 75 { return MutabaahPalette.emeraldPrimary.opacity(0.75) }
        if percent >= 40 { return MutabaahPalette.mintSoft }
        if percent > 0 { return MutabaahPalette.goldAccent.opacity(0.35) }
        return MutabaahPalette.mutedSurface
    }

    private func heatmapTextColor(entry: DailyMutabaah, isFuture: Bool) -> Color {
        if isFuture { return MutabaahPalette.inkMuted.opacity(0.45) }
        if entry.progressPercent >= 75 { return .white }
        if entry.progressPercent >= 40 { return MutabaahPalette.emeraldDark }
        return MutabaahPalette.inkPrimary
    }
}
