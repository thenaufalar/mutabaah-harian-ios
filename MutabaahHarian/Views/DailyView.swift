import SwiftUI

struct DailyView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    @State private var editingCounterHabit: HabitItem?
    @State private var counterInputText = ""

    private var today: Date {
        MutabaahDate.startOfDay(Date())
    }

    private var isToday: Bool {
        MutabaahDate.dateKey(from: viewModel.selectedDate) == MutabaahDate.dateKey(from: today)
    }

    private var canGoForward: Bool {
        viewModel.selectedDate < today
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                dateNavigatorBar
                heroProgressCard

                HStack {
                    Text("Amalan Harian (\(viewModel.dailyEntry.totalItems))")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Spacer()
                    Button {
                        viewModel.selectedTab = .habits
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: "slider.horizontal.3")
                                .font(.system(size: 13, weight: .semibold))
                            Text("Atur")
                                .font(.system(size: 13, weight: .bold))
                        }
                        .foregroundStyle(MutabaahPalette.emeraldPrimary)
                    }
                }
                .padding(.top, 4)

                if viewModel.dailyEntry.habits.isEmpty {
                    VStack(spacing: 8) {
                        Text("Daftar amalan masih kosong")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(MutabaahPalette.inkPrimary)
                        Button("Tambah Amalan") {
                            viewModel.selectedTab = .habits
                        }
                        .buttonStyle(.borderedProminent)
                        .tint(MutabaahPalette.emeraldPrimary)
                    }
                    .frame(maxWidth: .infinity)
                    .padding(20)
                    .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 18))
                } else {
                    VStack(spacing: 10) {
                        ForEach(viewModel.dailyEntry.habits) { habit in
                            if habit.type == .checkbox {
                                HabitChecklistRow(
                                    habit: habit,
                                    isDone: viewModel.dailyEntry.isDone(habit),
                                    onToggle: {
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            viewModel.toggleHabit(id: habit.id)
                                        }
                                    }
                                )
                            } else {
                                CounterHabitCard(
                                    habit: habit,
                                    currentValue: viewModel.dailyEntry.value(for: habit.id),
                                    isDone: viewModel.dailyEntry.isDone(habit),
                                    fraction: viewModel.dailyEntry.fraction(for: habit),
                                    onAdjust: { delta in
                                        withAnimation(.easeInOut(duration: 0.2)) {
                                            viewModel.adjustHabitValue(id: habit.id, by: delta)
                                        }
                                    },
                                    onOpenInput: {
                                        counterInputText = String(viewModel.dailyEntry.value(for: habit.id))
                                        editingCounterHabit = habit
                                    }
                                )
                            }
                        }
                    }
                }

                DeveloperCreditFooter()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
        .navigationTitle("Mutabaah Harian")
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            editingCounterHabit?.name ?? "Ubah Jumlah",
            isPresented: Binding(
                get: { editingCounterHabit != nil },
                set: { if !$0 { editingCounterHabit = nil } }
            )
        ) {
            TextField("Jumlah", text: $counterInputText)
                .keyboardType(.numberPad)
            Button("Batal", role: .cancel) {
                editingCounterHabit = nil
            }
            Button("Simpan") {
                if let habit = editingCounterHabit {
                    let parsed = Int(counterInputText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                    viewModel.setHabitValue(id: habit.id, value: max(0, parsed))
                }
                editingCounterHabit = nil
            }
        } message: {
            if let habit = editingCounterHabit {
                let unitSuffix = habit.displayUnit.isEmpty ? "" : " \(habit.displayUnit)"
                Text("Masukkan jumlah hari ini (target harian: \(habit.safeTarget)\(unitSuffix)).")
            }
        }
    }

    private var dateNavigatorBar: some View {
        HStack(spacing: 8) {
            Button {
                viewModel.shiftDate(by: -1)
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .frame(width: 36, height: 36)
            }

            Spacer()

            VStack(spacing: 2) {
                Text(isToday ? "Hari Ini" : "Catatan Tanggal")
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.emeraldPrimary)
                Text(MutabaahDate.formatFullIndonesianDate(viewModel.selectedDate))
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(MutabaahPalette.inkPrimary)
                    .lineLimit(1)
            }

            Spacer()

            if !isToday {
                Button("Hari Ini") {
                    viewModel.selectDate(today)
                }
                .font(.system(size: 12, weight: .bold))
                .foregroundStyle(MutabaahPalette.emeraldPrimary)
            }

            Button {
                viewModel.shiftDate(by: 1)
            } label: {
                Image(systemName: "chevron.right")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(canGoForward ? MutabaahPalette.inkPrimary : MutabaahPalette.inkMuted.opacity(0.35))
                    .frame(width: 36, height: 36)
            }
            .disabled(!canGoForward)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }

    private var heroProgressCard: some View {
        let entry = viewModel.dailyEntry
        let statusText: String = {
            if entry.totalItems == 0 { return "Tambahkan amalan untuk mulai melacak ibadah." }
            if entry.isAllCompleted { return "Alhamdulillah, semua target hari ini tuntas!" }
            if entry.progressPercent >= 65 { return "MasyaAllah, tinggal sedikit lagi tuntas." }
            if entry.hasAnyProgress { return "Bismillah, teruskan langkah kebaikan." }
            return isToday ? "Bismillah, awali hari dengan amalan terbaik." : "Belum ada catatan ibadah di tanggal ini."
        }()

        return HStack(spacing: 16) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.22), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: entry.progressFraction)
                    .stroke(MutabaahPalette.goldHighlight, style: StrokeStyle(lineWidth: 9, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.4), value: entry.progressFraction)
                Text("\(entry.progressPercent)%")
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(.white)
            }
            .frame(width: 84, height: 84)

            VStack(alignment: .leading, spacing: 6) {
                Text("\(entry.completedCount) dari \(entry.totalItems) amalan tuntas")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)
                Text(statusText)
                    .font(.system(size: 12))
                    .foregroundStyle(.white.opacity(0.88))
                    .lineLimit(2)

                HStack(spacing: 5) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 12))
                        .foregroundStyle(MutabaahPalette.goldHighlight)
                    Text(viewModel.currentStreak > 0 ? "Istiqomah \(viewModel.currentStreak) hari" : "Mulai streak hari ini")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.16), in: Capsule())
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
            in: RoundedRectangle(cornerRadius: 24)
        )
    }
}

private struct HabitChecklistRow: View {
    let habit: HabitItem
    let isDone: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(isDone ? MutabaahPalette.emeraldPrimary.opacity(0.16) : MutabaahPalette.mutedSurface)
                        .frame(width: 42, height: 42)
                    Image(systemName: habit.sfSymbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.system(size: 15, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .lineLimit(1)
                    if !habit.subtitle.isEmpty {
                        Text(habit.subtitle)
                            .font(.system(size: 12))
                            .foregroundStyle(MutabaahPalette.inkMuted)
                            .lineLimit(1)
                    }
                }

                Spacer()

                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 26))
                    .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted.opacity(0.5))
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(isDone ? MutabaahPalette.doneContainer : MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 18))
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isDone ? MutabaahPalette.emeraldPrimary.opacity(0.55) : MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

private struct CounterHabitCard: View {
    let habit: HabitItem
    let currentValue: Int
    let isDone: Bool
    let fraction: Double
    let onAdjust: (Int) -> Void
    let onOpenInput: () -> Void

    private var steps: [Int] {
        let target = habit.safeTarget
        if target >= 50 { return [-10, 10, 25, 50] }
        if target >= 15 { return [-1, 1, 2, 5] }
        return [-1, 1, 2, 3]
    }

    var body: some View {
        let target = habit.safeTarget
        let unitSuffix = habit.displayUnit.isEmpty ? "" : " \(habit.displayUnit)"
        let remaining = max(0, target - currentValue)
        let extra = max(0, currentValue - target)
        let subText: String = {
            if extra > 0 { return "Target tercapai (+\(extra)\(unitSuffix) ekstra)" }
            if isDone { return "Alhamdulillah target \(target)\(unitSuffix) tercapai" }
            return "Target \(target)\(unitSuffix) • kurang \(remaining)\(unitSuffix)"
        }()

        VStack(spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(MutabaahPalette.emeraldPrimary.opacity(0.14))
                        .frame(width: 42, height: 42)
                    Image(systemName: habit.sfSymbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.emeraldPrimary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.name)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .lineLimit(1)
                    Text(subText)
                        .font(.system(size: 12))
                        .foregroundStyle(isDone ? MutabaahPalette.doneText : MutabaahPalette.inkMuted)
                        .lineLimit(1)
                }

                Spacer(minLength: 4)

                Text("\(currentValue)/\(target)\(unitSuffix)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(isDone ? .white : MutabaahPalette.goldAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.goldAccent.opacity(0.18), in: Capsule())
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(MutabaahPalette.mutedSurface)
                        .frame(height: 9)
                    Capsule()
                        .fill(MutabaahPalette.emeraldPrimary)
                        .frame(width: max(0, geo.size.width * fraction), height: 9)
                        .animation(.easeOut(duration: 0.3), value: fraction)
                }
            }
            .frame(height: 9)

            HStack(spacing: 8) {
                Button {
                    onAdjust(steps[0])
                } label: {
                    Text("\(steps[0])")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(currentValue > 0 ? MutabaahPalette.inkPrimary : MutabaahPalette.inkMuted.opacity(0.4))
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(MutabaahPalette.cardBg, in: Capsule())
                        .overlay(Capsule().stroke(MutabaahPalette.outlineSoft, lineWidth: 1))
                }
                .disabled(currentValue <= 0)

                Button {
                    onAdjust(steps[1])
                } label: {
                    Text("+\(steps[1])")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(MutabaahPalette.doneText)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(MutabaahPalette.doneContainer, in: Capsule())
                }

                Button {
                    onAdjust(steps[2])
                } label: {
                    Text("+\(steps[2])")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(MutabaahPalette.emeraldPrimary, in: Capsule())
                }

                Button {
                    onAdjust(steps[3])
                } label: {
                    Text("+\(steps[3])")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 34)
                        .background(MutabaahPalette.emeraldDark, in: Capsule())
                }

                Button(action: onOpenInput) {
                    Image(systemName: "pencil")
                        .font(.system(size: 13, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .frame(width: 38, height: 34)
                        .background(MutabaahPalette.cardBg, in: Capsule())
                        .overlay(Capsule().stroke(MutabaahPalette.outlineSoft, lineWidth: 1))
                }
            }
        }
        .padding(15)
        .background(isDone ? MutabaahPalette.doneContainer : MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(isDone ? MutabaahPalette.emeraldPrimary.opacity(0.55) : MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }
}
