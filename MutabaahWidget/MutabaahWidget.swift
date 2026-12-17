import AppIntents
import SwiftUI
import WidgetKit

struct MutabaahWidgetEntry: TimelineEntry {
    let date: Date
    let record: DailyMutabaah
}

struct MutabaahTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MutabaahWidgetEntry {
        MutabaahWidgetEntry(
            date: Date(),
            record: DailyMutabaah(
                dateKey: MutabaahDate.dateKey(from: Date()),
                tahajud: true,
                matsurotPagi: true,
                sedekahSubuh: false,
                dhuha: true,
                matsurotPetang: false,
                ngajiPages: 12
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MutabaahWidgetEntry) -> Void) {
        let now = Date()
        let entry = MutabaahWidgetEntry(
            date: now,
            record: MutabaahStore.shared.entry(for: now)
        )
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MutabaahWidgetEntry>) -> Void) {
        let now = Date()
        let record = MutabaahStore.shared.entry(for: now)
        let entry = MutabaahWidgetEntry(date: now, record: record)
        let nextMidnight = MutabaahDate.addingDays(1, to: MutabaahDate.startOfDay(now))
        let timeline = Timeline(entries: [entry], policy: .after(nextMidnight))
        completion(timeline)
    }
}

struct MutabaahHomeWidget: Widget {
    let kind: String = "MutabaahHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MutabaahTimelineProvider()) { entry in
            MutabaahWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Mutabaah Harian")
        .description("Centang amalan harian dan pantau progress ngaji langsung dari layar depan iPhone.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct MutabaahWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MutabaahWidgetEntry

    var body: some View {
        Group {
            if family == .systemLarge {
                largeBody
            } else {
                mediumBody
            }
        }
        .containerBackground(MutabaahPalette.cardBg, for: .widget)
    }

    // MARK: - Medium Widget (4x2)

    private var mediumBody: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Mutabaah Harian")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .lineLimit(1)
                    Text("\(MutabaahDate.formatShortWidgetDate(entry.date)) • \(entry.record.completedCount)/\(TOTAL_DAILY_ITEMS) tuntas")
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                        .lineLimit(1)
                }
                Spacer(minLength: 4)
                Text("\(entry.record.progressPercent)%")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(MutabaahPalette.emeraldPrimary, in: Capsule())
            }

            WidgetProgressBar(fraction: entry.record.progressFraction, height: 5)

            VStack(spacing: 5) {
                HStack(spacing: 6) {
                    WidgetCompactHabitChip(habit: .tahajud, isDone: entry.record.tahajud)
                    WidgetCompactHabitChip(habit: .matsurotPagi, isDone: entry.record.matsurotPagi)
                }
                HStack(spacing: 6) {
                    WidgetCompactHabitChip(habit: .sedekahSubuh, isDone: entry.record.sedekahSubuh)
                    WidgetCompactHabitChip(habit: .dhuha, isDone: entry.record.dhuha)
                }
                HStack(spacing: 6) {
                    WidgetCompactHabitChip(habit: .matsurotPetang, isDone: entry.record.matsurotPetang)
                    mediumNgajiChip
                }
            }
        }
        .padding(.vertical, 2)
    }

    private var mediumNgajiChip: some View {
        let pages = entry.record.safeNgajiPages
        let isDone = entry.record.isNgajiDone
        return HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 0) {
                Text("Ngaji")
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.inkMuted)
                Text("\(pages)/\(NGAJI_TARGET_PAGES)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkPrimary)
                    .lineLimit(1)
            }
            Spacer(minLength: 2)
            Button(intent: AdjustNgajiIntent(delta: -1)) {
                Text("-1")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .frame(width: 24, height: 22)
                    .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)

            Button(intent: AdjustNgajiIntent(delta: 1)) {
                Text("+1")
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 22)
                    .background(MutabaahPalette.emeraldPrimary, in: RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 7)
        .frame(maxWidth: .infinity, minHeight: 28, maxHeight: 28)
        .background(
            isDone ? MutabaahPalette.doneContainer : MutabaahPalette.mutedSurface,
            in: RoundedRectangle(cornerRadius: 9)
        )
    }

    // MARK: - Large Widget (4x4)

    private var largeBody: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .center) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Mutabaah Harian")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Text("\(MutabaahDate.formatFullIndonesianDate(entry.date))")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }
                Spacer()
                VStack(alignment: .trailing, spacing: 2) {
                    Text("\(entry.record.progressPercent)%")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(MutabaahPalette.emeraldPrimary, in: Capsule())
                    Text("\(entry.record.completedCount)/\(TOTAL_DAILY_ITEMS) amalan")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }
            }

            WidgetProgressBar(fraction: entry.record.progressFraction, height: 7)

            VStack(spacing: 6) {
                ForEach(HabitType.allCases) { habit in
                    WidgetLargeHabitRow(habit: habit, isDone: entry.record.isDone(habit))
                }
            }

            largeNgajiCard
        }
        .padding(.vertical, 2)
    }

    private var largeNgajiCard: some View {
        let pages = entry.record.safeNgajiPages
        let isDone = entry.record.isNgajiDone
        return VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: "book.closed.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.emeraldPrimary)
                Text("Ngaji Al-Qur'an")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                Spacer()
                Text(isDone ? "\(pages)/\(NGAJI_TARGET_PAGES) hal ✓" : "\(pages)/\(NGAJI_TARGET_PAGES) hal")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.goldAccent)
            }

            WidgetProgressBar(fraction: entry.record.ngajiFraction, height: 5)

            HStack(spacing: 6) {
                Button(intent: AdjustNgajiIntent(delta: -1)) {
                    Text("-1")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .frame(maxWidth: .infinity, minHeight: 26)
                        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)

                Button(intent: AdjustNgajiIntent(delta: 1)) {
                    Text("+1")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 26)
                        .background(MutabaahPalette.emeraldPrimary, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)

                Button(intent: AdjustNgajiIntent(delta: 2)) {
                    Text("+2")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 26)
                        .background(MutabaahPalette.emeraldDark, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(9)
        .background(
            isDone ? MutabaahPalette.doneContainer : MutabaahPalette.mutedSurface,
            in: RoundedRectangle(cornerRadius: 12)
        )
    }
}

private struct WidgetCompactHabitChip: View {
    let habit: HabitType
    let isDone: Bool

    var body: some View {
        Button(intent: ToggleHabitIntent(habit: habit)) {
            HStack(spacing: 5) {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                Text(habit.shortLabel)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(isDone ? MutabaahPalette.doneText : MutabaahPalette.inkPrimary)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.horizontal, 8)
            .frame(maxWidth: .infinity, minHeight: 28, maxHeight: 28)
            .background(
                isDone ? MutabaahPalette.doneContainer : MutabaahPalette.mutedSurface,
                in: RoundedRectangle(cornerRadius: 9)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct WidgetLargeHabitRow: View {
    let habit: HabitType
    let isDone: Bool

    var body: some View {
        Button(intent: ToggleHabitIntent(habit: habit)) {
            HStack(spacing: 8) {
                Image(systemName: habit.sfSymbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                    .frame(width: 18)
                Text(habit.label)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .lineLimit(1)
                Spacer()
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted.opacity(0.6))
            }
            .padding(.horizontal, 10)
            .frame(maxWidth: .infinity, minHeight: 30)
            .background(
                isDone ? MutabaahPalette.doneContainer : MutabaahPalette.mutedSurface,
                in: RoundedRectangle(cornerRadius: 10)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct WidgetProgressBar: View {
    let fraction: Double
    let height: CGFloat

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                Capsule()
                    .fill(MutabaahPalette.mutedSurface)
                Capsule()
                    .fill(MutabaahPalette.emeraldPrimary)
                    .frame(width: max(0, geo.size.width * min(max(fraction, 0), 1)))
            }
        }
        .frame(height: height)
    }
}
