import AppIntents
import SwiftUI
import WidgetKit

struct MutabaahWidgetEntry: TimelineEntry {
    let date: Date
    let record: DailyMutabaah
}

struct MutabaahTimelineProvider: TimelineProvider {
    func placeholder(in context: Context) -> MutabaahWidgetEntry {
        let habits = defaultHabits()
        return MutabaahWidgetEntry(
            date: Date(),
            record: DailyMutabaah(
                dateKey: MutabaahDate.dateKey(from: Date()),
                habits: habits,
                values: ["tahajud": 1, "matsurot_pagi": 1, "dhuha": 1, "ngaji": 12]
            )
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (MutabaahWidgetEntry) -> Void) {
        let now = Date()
        completion(MutabaahWidgetEntry(date: now, record: MutabaahStore.shared.entry(for: now)))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MutabaahWidgetEntry>) -> Void) {
        let now = Date()
        let entry = MutabaahWidgetEntry(date: now, record: MutabaahStore.shared.entry(for: now))
        let nextMidnight = MutabaahDate.addingDays(1, to: MutabaahDate.startOfDay(now))
        completion(Timeline(entries: [entry], policy: .after(nextMidnight)))
    }
}

struct MutabaahHomeWidget: Widget {
    let kind: String = "MutabaahHomeWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: MutabaahTimelineProvider()) { entry in
            MutabaahWidgetEntryView(entry: entry)
        }
        .configurationDisplayName("Mutabaah Harian")
        .description("Centang amalan kustom dan pantau progress langsung dari layar depan iPhone.")
        .supportedFamilies([.systemMedium, .systemLarge])
    }
}

struct MutabaahWidgetEntryView: View {
    @Environment(\.widgetFamily) private var family
    let entry: MutabaahWidgetEntry

    private var checkboxHabits: [HabitItem] {
        Array(entry.record.habits.filter { $0.type == .checkbox }.prefix(5))
    }

    private var firstCounterHabit: HabitItem? {
        entry.record.habits.first(where: { $0.type == .counter })
    }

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
        let checks = checkboxHabits
        return VStack(alignment: .leading, spacing: 6) {
            HStack(alignment: .center, spacing: 6) {
                VStack(alignment: .leading, spacing: 1) {
                    Text("Mutabaah Harian")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .lineLimit(1)
                    Text("\(MutabaahDate.formatShortWidgetDate(entry.date)) • \(entry.record.completedCount)/\(entry.record.totalItems) tuntas")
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
                if checks.count > 0 {
                    HStack(spacing: 6) {
                        WidgetCompactHabitChip(habit: checks[0], isDone: entry.record.isDone(checks[0]))
                        if checks.count > 1 {
                            WidgetCompactHabitChip(habit: checks[1], isDone: entry.record.isDone(checks[1]))
                        } else {
                            Color.clear.frame(maxWidth: .infinity, minHeight: 28, maxHeight: 28)
                        }
                    }
                }
                if checks.count > 2 {
                    HStack(spacing: 6) {
                        WidgetCompactHabitChip(habit: checks[2], isDone: entry.record.isDone(checks[2]))
                        if checks.count > 3 {
                            WidgetCompactHabitChip(habit: checks[3], isDone: entry.record.isDone(checks[3]))
                        } else {
                            Color.clear.frame(maxWidth: .infinity, minHeight: 28, maxHeight: 28)
                        }
                    }
                }
                HStack(spacing: 6) {
                    if checks.count > 4 {
                        WidgetCompactHabitChip(habit: checks[4], isDone: entry.record.isDone(checks[4]))
                    } else {
                        Spacer(minLength: 0)
                    }
                    if let counter = firstCounterHabit {
                        mediumCounterChip(habit: counter)
                    }
                }
            }
        }
        .padding(.vertical, 2)
    }

    private func mediumCounterChip(habit: HabitItem) -> some View {
        let val = entry.record.value(for: habit.id)
        let target = habit.safeTarget
        let isDone = entry.record.isDone(habit)
        let step = target >= 50 ? 10 : 1

        return HStack(spacing: 4) {
            VStack(alignment: .leading, spacing: 0) {
                Text(habit.name)
                    .font(.system(size: 9, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.inkMuted)
                    .lineLimit(1)
                Text("\(val)/\(target)")
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkPrimary)
                    .lineLimit(1)
            }
            Spacer(minLength: 2)
            Button(intent: AdjustCounterIntent(habitId: habit.id, delta: -step)) {
                Text("-\(step)")
                    .font(.system(size: 9.5, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .frame(width: 24, height: 22)
                    .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 6))
            }
            .buttonStyle(.plain)

            Button(intent: AdjustCounterIntent(habitId: habit.id, delta: step)) {
                Text("+\(step)")
                    .font(.system(size: 9.5, weight: .bold))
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
                    Text(MutabaahDate.formatFullIndonesianDate(entry.date))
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
                    Text("\(entry.record.completedCount)/\(entry.record.totalItems) amalan")
                        .font(.system(size: 10, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }
            }

            WidgetProgressBar(fraction: entry.record.progressFraction, height: 7)

            VStack(spacing: 6) {
                ForEach(checkboxHabits) { habit in
                    WidgetLargeHabitRow(habit: habit, isDone: entry.record.isDone(habit))
                }
            }

            if let counter = firstCounterHabit {
                largeCounterCard(habit: counter)
            }
        }
        .padding(.vertical, 2)
    }

    private func largeCounterCard(habit: HabitItem) -> some View {
        let val = entry.record.value(for: habit.id)
        let target = habit.safeTarget
        let isDone = entry.record.isDone(habit)
        let unitSuffix = habit.displayUnit.isEmpty ? "" : " \(habit.displayUnit)"
        let mStep = target >= 50 ? -10 : -1
        let p1Step = target >= 50 ? 10 : 1
        let p2Step = target >= 50 ? 25 : 2

        return VStack(spacing: 6) {
            HStack(spacing: 8) {
                Image(systemName: habit.sfSymbol)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.emeraldPrimary)
                Text(habit.name)
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .lineLimit(1)
                Spacer()
                Text(isDone ? "\(val)/\(target)\(unitSuffix) ✓" : "\(val)/\(target)\(unitSuffix)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.goldAccent)
            }

            WidgetProgressBar(fraction: entry.record.fraction(for: habit), height: 5)

            HStack(spacing: 6) {
                Button(intent: AdjustCounterIntent(habitId: habit.id, delta: mStep)) {
                    Text("\(mStep)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .frame(maxWidth: .infinity, minHeight: 26)
                        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)

                Button(intent: AdjustCounterIntent(habitId: habit.id, delta: p1Step)) {
                    Text("+\(p1Step)")
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 26)
                        .background(MutabaahPalette.emeraldPrimary, in: RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)

                Button(intent: AdjustCounterIntent(habitId: habit.id, delta: p2Step)) {
                    Text("+\(p2Step)")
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
    let habit: HabitItem
    let isDone: Bool

    var body: some View {
        Button(intent: ToggleHabitIntent(habitId: habit.id)) {
            HStack(spacing: 5) {
                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                Text(habit.name)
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
    let habit: HabitItem
    let isDone: Bool

    var body: some View {
        Button(intent: ToggleHabitIntent(habitId: habit.id)) {
            HStack(spacing: 8) {
                Image(systemName: habit.sfSymbol)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                    .frame(width: 18)
                Text(habit.name)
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
