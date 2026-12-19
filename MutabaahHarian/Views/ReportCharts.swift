import SwiftUI

struct RapotHeroCard: View {
    let periodLabel: String
    let averagePercent: Int
    let previousAveragePercent: Int?
    let previousLabel: String
    let detailText: String

    private var grade: ReportGrade {
        evaluateReportGrade(averagePercent)
    }

    private var ringColor: Color {
        if averagePercent >= 90 { return MutabaahPalette.goldHighlight }
        if averagePercent >= 75 { return Color(red: 0.56, green: 0.94, blue: 0.81) }
        if averagePercent >= 50 { return MutabaahPalette.goldHighlight.opacity(0.9) }
        if averagePercent > 0 { return Color(red: 0.96, green: 0.71, blue: 0.40) }
        return Color.white.opacity(0.4)
    }

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.22), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: CGFloat(min(max(averagePercent, 0), 100)) / 100.0)
                    .stroke(ringColor, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.45), value: averagePercent)
                VStack(spacing: 1) {
                    Text("\(averagePercent)%")
                        .font(.system(size: 20, weight: .heavy))
                        .foregroundStyle(.white)
                    Text(periodLabel)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(.white.opacity(0.8))
                }
            }
            .frame(width: 92, height: 92)

            VStack(alignment: .leading, spacing: 6) {
                HStack(spacing: 5) {
                    Image(systemName: "trophy.fill")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(MutabaahPalette.goldHighlight)
                    Text(grade.letter == "-" ? grade.title : "Predikat \(grade.letter) • \(grade.title)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundStyle(.white)
                        .lineLimit(1)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.white.opacity(0.18), in: Capsule())

                Text(detailText)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .lineLimit(2)

                Text(grade.message)
                    .font(.system(size: 11, weight: .regular))
                    .foregroundStyle(.white.opacity(0.86))
                    .lineLimit(2)

                if let prev = previousAveragePercent {
                    let delta = averagePercent - prev
                    HStack(spacing: 4) {
                        if delta != 0 {
                            Image(systemName: delta > 0 ? "arrow.up.right" : "arrow.down.right")
                                .font(.system(size: 10, weight: .bold))
                        }
                        Text(delta > 0 ? "+\(delta)% vs \(previousLabel)" : delta < 0 ? "\(delta)% vs \(previousLabel)" : "Sama vs \(previousLabel)")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 9)
                    .padding(.vertical, 3)
                    .background(
                        (delta > 0 ? Color.green.opacity(0.32) : delta < 0 ? Color.orange.opacity(0.35) : Color.white.opacity(0.14)),
                        in: Capsule()
                    )
                }
            }
            Spacer(minLength: 0)
        }
        .padding(18)
        .background(
            LinearGradient(
                colors: [MutabaahPalette.emeraldDark, MutabaahPalette.emeraldPrimary, MutabaahPalette.emeraldLight],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 22)
        )
    }
}

struct MetricMiniCard: View {
    let label: String
    let value: String
    let caption: String

    var body: some View {
        VStack(alignment: .leading, spacing: 3) {
            Text(label)
                .font(.system(size: 11, weight: .medium))
                .foregroundStyle(MutabaahPalette.inkMuted)
                .lineLimit(1)
            Text(value)
                .font(.system(size: 17, weight: .heavy))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
                .lineLimit(1)
                .minimumScaleFactor(0.75)
            Text(caption)
                .font(.system(size: 10, weight: .medium))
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

struct DailyBarTrendChartCard: View {
    let days: [DailyMutabaah]
    let todayKey: String
    let onDayClick: (Date) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Grafik & Tren Harian")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                Text("Ketuk hari untuk membuka catatan tanggal tersebut")
                    .font(.system(size: 12))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            }

            HStack(spacing: 6) {
                ForEach(days, id: \.dateKey) { day in
                    let isFuture = day.dateKey > todayKey
                    let isToday = day.dateKey == todayKey
                    Text(isFuture ? "-" : "\(day.progressPercent)%")
                        .font(.system(size: 10, weight: isToday ? .heavy : .medium))
                        .foregroundStyle(isToday ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                        .frame(maxWidth: .infinity)
                }
            }

            ZStack {
                // Dashed gridlines
                GeometryReader { geo in
                    Path { p in
                        for level in [CGFloat(0), 0.5, 1.0] {
                            let y = geo.size.height * (1 - level)
                            p.move(to: CGPoint(x: 0, y: y))
                            p.addLine(to: CGPoint(x: geo.size.width, y: y))
                        }
                    }
                    .stroke(MutabaahPalette.outlineSoft.opacity(0.75), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))
                }

                // Tappable bar columns
                HStack(alignment: .bottom, spacing: 6) {
                    ForEach(days, id: \.dateKey) { day in
                        let isFuture = day.dateKey > todayKey
                        let fraction = isFuture ? 0.0 : max(day.progressFraction, day.progressPercent > 0 ? 0.06 : 0.03)
                        let color: Color = isFuture ? MutabaahPalette.mutedSurface
                            : day.isAllCompleted ? MutabaahPalette.emeraldPrimary
                            : day.progressPercent >= 50 ? MutabaahPalette.emeraldPrimary.opacity(0.72)
                            : day.progressPercent > 0 ? MutabaahPalette.goldAccent
                            : MutabaahPalette.mutedSurface

                        Button {
                            if !isFuture, let date = MutabaahDate.date(fromKey: day.dateKey) {
                                onDayClick(date)
                            }
                        } label: {
                            GeometryReader { geo in
                                ZStack(alignment: .bottom) {
                                    RoundedRectangle(cornerRadius: 7)
                                        .fill(MutabaahPalette.mutedSurface.opacity(0.6))
                                        .frame(width: 22, height: geo.size.height)
                                    if !isFuture {
                                        RoundedRectangle(cornerRadius: 7)
                                            .fill(color)
                                            .frame(width: 22, height: max(3, geo.size.height * fraction))
                                    }
                                }
                                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
                            }
                        }
                        .buttonStyle(.plain)
                        .disabled(isFuture)
                    }
                }

                // Gold trend polyline overlay
                GeometryReader { geo in
                    let count = max(1, days.count)
                    let slot = geo.size.width / CGFloat(count)
                    let pts: [CGPoint] = days.enumerated().compactMap { idx, day in
                        if day.dateKey > todayKey { return nil }
                        let x = slot * CGFloat(idx) + slot / 2
                        let y = min(max(geo.size.height * (1 - day.progressFraction), 4), geo.size.height - 4)
                        return CGPoint(x: x, y: y)
                    }
                    if pts.count >= 2 {
                        Path { p in
                            p.move(to: pts[0])
                            for pt in pts.dropFirst() {
                                p.addLine(to: pt)
                            }
                        }
                        .stroke(MutabaahPalette.goldAccent, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                    }
                    ForEach(Array(pts.enumerated()), id: \.offset) { _, pt in
                        Circle()
                            .fill(Color.white)
                            .frame(width: 8, height: 8)
                            .overlay(Circle().fill(MutabaahPalette.goldAccent).frame(width: 5, height: 5))
                            .position(pt)
                    }
                }
                .allowsHitTesting(false)
            }
            .frame(height: 108)

            HStack(spacing: 6) {
                ForEach(days, id: \.dateKey) { day in
                    let isToday = day.dateKey == todayKey
                    let isFuture = day.dateKey > todayKey
                    let label = MutabaahDate.date(fromKey: day.dateKey).map { MutabaahDate.dayShortName($0) } ?? ""
                    Text(label)
                        .font(.system(size: 11, weight: isToday ? .heavy : .medium))
                        .foregroundStyle(isToday ? MutabaahPalette.emeraldPrimary : (isFuture ? MutabaahPalette.inkMuted.opacity(0.55) : MutabaahPalette.inkPrimary))
                        .frame(maxWidth: .infinity)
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

struct MonthlyTrendAreaChartCard: View {
    let days: [DailyMutabaah]
    let todayKey: String
    let selectedDateKey: String

    private var elapsed: [DailyMutabaah] {
        days.filter { $0.dateKey <= todayKey }
    }

    private var avgPercent: Int {
        guard !elapsed.isEmpty else { return 0 }
        let sum = elapsed.reduce(0) { $0 + $1.progressPercent }
        return Int((Double(sum) / Double(elapsed.count)).rounded())
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Grafik Tren Bulanan")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Text("Konsistensi harian sepanjang bulan ini")
                        .font(.system(size: 12))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }
                Spacer()
                Text("Rata-rata \(avgPercent)%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(MutabaahPalette.doneText)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 4)
                    .background(MutabaahPalette.doneContainer, in: Capsule())
            }

            HStack(alignment: .center, spacing: 8) {
                VStack(alignment: .trailing) {
                    Text("100%")
                    Spacer()
                    Text("50%")
                    Spacer()
                    Text("0%")
                }
                .font(.system(size: 9, weight: .medium))
                .foregroundStyle(MutabaahPalette.inkMuted)
                .frame(height: 120)

                GeometryReader { geo in
                    let padTop: CGFloat = 6
                    let padBottom: CGFloat = 6
                    let plotH = max(1, geo.size.height - padTop - padBottom)
                    let stepX = geo.size.width / CGFloat(max(1, days.count - 1))
                    let points: [(DailyMutabaah, CGPoint)] = days.enumerated().compactMap { idx, day in
                        guard day.dateKey <= todayKey else { return nil }
                        let x = CGFloat(idx) * stepX
                        let y = padTop + plotH * CGFloat(1.0 - day.progressFraction)
                        return (day, CGPoint(x: x, y: y))
                    }

                    ZStack {
                        Path { p in
                            for level in [CGFloat(0), 0.5, 1.0] {
                                let y = padTop + plotH * (1 - level)
                                p.move(to: CGPoint(x: 0, y: y))
                                p.addLine(to: CGPoint(x: geo.size.width, y: y))
                            }
                        }
                        .stroke(MutabaahPalette.outlineSoft.opacity(0.7), style: StrokeStyle(lineWidth: 1, dash: [4, 4]))

                        if points.count >= 2 {
                            Path { p in
                                p.move(to: points[0].1)
                                for item in points.dropFirst() { p.addLine(to: item.1) }
                                p.addLine(to: CGPoint(x: points.last!.1.x, y: padTop + plotH))
                                p.addLine(to: CGPoint(x: points[0].1.x, y: padTop + plotH))
                                p.closeSubpath()
                            }
                            .fill(
                                LinearGradient(
                                    colors: [MutabaahPalette.emeraldPrimary.opacity(0.32), MutabaahPalette.emeraldPrimary.opacity(0.02)],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                            )

                            Path { p in
                                p.move(to: points[0].1)
                                for item in points.dropFirst() { p.addLine(to: item.1) }
                            }
                            .stroke(MutabaahPalette.emeraldPrimary, style: StrokeStyle(lineWidth: 2.3, lineCap: .round, lineJoin: .round))
                        }

                        ForEach(Array(points.enumerated()), id: \.offset) { _, pair in
                            if pair.0.dateKey == selectedDateKey {
                                Circle()
                                    .fill(MutabaahPalette.goldAccent.opacity(0.28))
                                    .frame(width: 14, height: 14)
                                    .position(pair.1)
                                Circle()
                                    .fill(MutabaahPalette.goldAccent)
                                    .frame(width: 7, height: 7)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 1.5))
                                    .position(pair.1)
                            } else if pair.0.isAllCompleted {
                                Circle()
                                    .fill(MutabaahPalette.emeraldPrimary)
                                    .frame(width: 5.5, height: 5.5)
                                    .overlay(Circle().stroke(Color.white, lineWidth: 1))
                                    .position(pair.1)
                            }
                        }
                    }
                }
                .frame(height: 120)
            }

            HStack {
                ForEach([1, 8, 15, 22, days.count], id: \.self) { tick in
                    Text("\(tick)")
                        .font(.system(size: 10))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                    if tick != days.count { Spacer() }
                }
            }
            .padding(.leading, 32)
        }
        .padding(16)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }
}

struct YearlyMonthlyBarChartCard: View {
    let buckets: [MonthlyBucket]
    let averagePercent: Int
    let currentYearMonth: YearMonthValue
    let onMonthClick: (YearMonthValue) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerRow
            valueLabelsRow
            chartPlotArea
            monthLabelsRow
        }
        .padding(16)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private var headerRow: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Grafik 12 Bulan")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                Text("Ketuk bulan untuk membuka rapot bulanan")
                    .font(.system(size: 12))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            }
            Spacer()
            Text("Avg \(averagePercent)%")
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(MutabaahPalette.goldAccent)
                .padding(.horizontal, 9)
                .padding(.vertical, 4)
                .background(MutabaahPalette.goldAccent.opacity(0.16), in: Capsule())
        }
    }

    private var valueLabelsRow: some View {
        HStack(spacing: 3) {
            ForEach(buckets) { b in
                let isCurrent = b.yearMonth == currentYearMonth
                Text(b.isFuture ? "" : "\(b.averagePercent)")
                    .font(.system(size: 9, weight: isCurrent ? .heavy : .medium))
                    .foregroundStyle(isCurrent ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    private var chartPlotArea: some View {
        ZStack {
            gridLinesOverlay
            barsRow
        }
        .frame(height: 112)
    }

    private var gridLinesOverlay: some View {
        GeometryReader { geo in
            Path { p in
                for level in [CGFloat(0), 0.5, 1.0] {
                    let y = geo.size.height * (1 - level)
                    p.move(to: CGPoint(x: 0, y: y))
                    p.addLine(to: CGPoint(x: geo.size.width, y: y))
                }
            }
            .stroke(MutabaahPalette.outlineSoft.opacity(0.65), style: StrokeStyle(lineWidth: 1, dash: [3, 3]))

            if averagePercent > 0 {
                let avgY = geo.size.height * CGFloat(1.0 - Double(averagePercent) / 100.0)
                Path { p in
                    p.move(to: CGPoint(x: 0, y: avgY))
                    p.addLine(to: CGPoint(x: geo.size.width, y: avgY))
                }
                .stroke(MutabaahPalette.goldAccent.opacity(0.9), style: StrokeStyle(lineWidth: 1.5, dash: [5, 4]))
            }
        }
    }

    private var barsRow: some View {
        HStack(alignment: .bottom, spacing: 3) {
            ForEach(buckets) { bucket in
                YearlyBarCell(bucket: bucket) {
                    onMonthClick(bucket.yearMonth)
                }
            }
        }
    }

    private var monthLabelsRow: some View {
        HStack(spacing: 3) {
            ForEach(buckets) { b in
                let isCur = b.yearMonth == currentYearMonth
                let labelColor: Color = isCur ? MutabaahPalette.emeraldPrimary : (b.isFuture ? MutabaahPalette.inkMuted.opacity(0.5) : MutabaahPalette.inkPrimary)
                Text(MutabaahDate.monthShortName(b.yearMonth.month))
                    .font(.system(size: 9, weight: isCur ? .heavy : .medium))
                    .foregroundStyle(labelColor)
                    .frame(maxWidth: .infinity)
            }
        }
    }
}

private struct YearlyBarCell: View {
    let bucket: MonthlyBucket
    let onTap: () -> Void

    private var barColor: Color {
        if bucket.isFuture { return MutabaahPalette.mutedSurface }
        if bucket.averagePercent >= 85 { return MutabaahPalette.emeraldPrimary }
        if bucket.averagePercent >= 60 { return MutabaahPalette.emeraldPrimary.opacity(0.72) }
        if bucket.averagePercent > 0 { return MutabaahPalette.goldAccent }
        return MutabaahPalette.mutedSurface
    }

    private var barFraction: Double {
        if bucket.isFuture { return 0.0 }
        let raw = Double(bucket.averagePercent) / 100.0
        return max(raw, bucket.averagePercent > 0 ? 0.06 : 0.03)
    }

    var body: some View {
        Button(action: {
            if !bucket.isFuture { onTap() }
        }) {
            GeometryReader { geo in
                ZStack(alignment: .bottom) {
                    RoundedRectangle(cornerRadius: 5)
                        .fill(MutabaahPalette.mutedSurface.opacity(0.45))
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                    if !bucket.isFuture {
                        RoundedRectangle(cornerRadius: 5)
                            .fill(barColor)
                            .frame(maxWidth: .infinity)
                            .frame(height: max(3, geo.size.height * barFraction))
                    }
                }
            }
        }
        .buttonStyle(.plain)
        .disabled(bucket.isFuture)
    }
}

struct QuarterlyBreakdownCard: View {
    let quarters: [QuarterStat]

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                Text("Evaluasi per Kuartal")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                Text("Perbandingan konsistensi setiap 3 bulan")
                    .font(.system(size: 12))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            }

            HStack(spacing: 8) {
                ForEach(quarters) { q in
                    let frac = q.isFuture ? 0.0 : Double(q.averagePercent) / 100.0
                    let col: Color = q.isFuture ? MutabaahPalette.mutedSurface
                        : q.averagePercent >= 85 ? MutabaahPalette.emeraldPrimary
                        : q.averagePercent >= 60 ? MutabaahPalette.emeraldLight
                        : q.averagePercent > 0 ? MutabaahPalette.goldAccent
                        : MutabaahPalette.mutedSurface

                    VStack(spacing: 5) {
                        Text(q.label)
                            .font(.system(size: 13, weight: .heavy))
                            .foregroundStyle(MutabaahPalette.inkPrimary)
                        Text(q.rangeLabel)
                            .font(.system(size: 9.5))
                            .foregroundStyle(MutabaahPalette.inkMuted)
                        ZStack(alignment: .bottom) {
                            RoundedRectangle(cornerRadius: 7)
                                .fill(MutabaahPalette.outlineSoft.opacity(0.45))
                                .frame(width: 26, height: 54)
                            if !q.isFuture && frac > 0 {
                                RoundedRectangle(cornerRadius: 7)
                                    .fill(col)
                                    .frame(width: 26, height: max(5, 54 * frac))
                            }
                        }
                        .padding(.vertical, 3)
                        Text(q.isFuture ? "-" : "\(q.averagePercent)%")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(q.isFuture ? MutabaahPalette.inkMuted : MutabaahPalette.emeraldPrimary)
                        Text(q.isFuture ? "Mendatang" : "\(q.perfectDays) hr")
                            .font(.system(size: 9.5))
                            .foregroundStyle(MutabaahPalette.inkMuted)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(MutabaahPalette.mutedSurface.opacity(0.55), in: RoundedRectangle(cornerRadius: 14))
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

struct HabitConsistencyChartCard: View {
    let habitStats: [HabitStat]
    var title: String = "Konsistensi per Amalan"
    var showInsights: Bool = true

    private var strongest: HabitStat? {
        guard habitStats.count >= 2, habitStats.contains(where: { $0.completedDays > 0 || $0.totalValue > 0 }) else { return nil }
        return habitStats.max { $0.completionPercent < $1.completionPercent }
    }

    private var focus: HabitStat? {
        guard let top = strongest else { return nil }
        let low = habitStats.min { $0.completionPercent < $1.completionPercent }
        return low?.id == top.id ? nil : low
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(MutabaahPalette.inkPrimary)

            if showInsights, let top = strongest, let low = focus {
                HStack(spacing: 8) {
                    InsightPillView(label: "Paling Istiqomah", habitName: top.label, percent: top.completionPercent, tint: MutabaahPalette.emeraldPrimary)
                    InsightPillView(label: "Perlu Ditingkatkan", habitName: low.label, percent: low.completionPercent, tint: MutabaahPalette.goldAccent)
                }
            }

            if habitStats.isEmpty {
                Text("Belum ada amalan aktif. Tambahkan dari tab Amalan.")
                    .font(.system(size: 12))
                    .foregroundStyle(MutabaahPalette.inkMuted)
            } else {
                ForEach(habitStats) { stat in
                    let barColor: Color = stat.completionPercent >= 80 ? MutabaahPalette.emeraldPrimary
                        : stat.completionPercent >= 50 ? MutabaahPalette.emeraldLight
                        : stat.completionPercent > 0 ? MutabaahPalette.goldAccent
                        : MutabaahPalette.outlineSoft
                    let counterExtra: String = {
                        if stat.type == .counter && stat.totalValue > 0 {
                            let unit = stat.unit.isEmpty ? "" : " \(stat.unit)"
                            return " • \(stat.totalValue)\(unit)"
                        }
                        return ""
                    }()

                    HStack(spacing: 10) {
                        ZStack {
                            Circle()
                                .fill(barColor.opacity(0.14))
                                .frame(width: 34, height: 34)
                            Image(systemName: sfSymbolForIconKey(stat.iconKey))
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(barColor)
                        }
                        VStack(spacing: 5) {
                            HStack {
                                Text(stat.label)
                                    .font(.system(size: 12.5, weight: .semibold))
                                    .foregroundStyle(MutabaahPalette.inkPrimary)
                                    .lineLimit(1)
                                Spacer()
                                Text("\(stat.completedDays)/\(stat.totalDays) hr\(counterExtra)")
                                    .font(.system(size: 11))
                                    .foregroundStyle(MutabaahPalette.inkMuted)
                                    .lineLimit(1)
                                Text("\(stat.completionPercent)%")
                                    .font(.system(size: 11, weight: .heavy))
                                    .foregroundStyle(barColor)
                            }
                            GeometryReader { geo in
                                ZStack(alignment: .leading) {
                                    Capsule()
                                        .fill(MutabaahPalette.mutedSurface)
                                        .frame(height: 8)
                                    Capsule()
                                        .fill(barColor)
                                        .frame(width: max(0, geo.size.width * stat.completionRate), height: 8)
                                }
                            }
                            .frame(height: 8)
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
}

private struct InsightPillView: View {
    let label: String
    let habitName: String
    let percent: Int
    let tint: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(tint)
            Text(habitName)
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(MutabaahPalette.inkPrimary)
                .lineLimit(1)
            Text("\(percent)% tuntas")
                .font(.system(size: 10))
                .foregroundStyle(MutabaahPalette.inkMuted)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 10)
        .padding(.vertical, 8)
        .background(tint.opacity(0.11), in: RoundedRectangle(cornerRadius: 12))
    }
}

struct DeveloperCreditFooter: View {
    var body: some View {
        Text("Developed by Naufal A. R.")
            .font(.system(size: 11, weight: .medium))
            .foregroundStyle(MutabaahPalette.inkMuted.opacity(0.65))
            .frame(maxWidth: .infinity, alignment: .center)
            .padding(.top, 6)
            .padding(.bottom, 10)
    }
}
