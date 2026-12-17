import SwiftUI

struct DailyView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    @State private var showNgajiAlert = false
    @State private var ngajiInputText = ""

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
            VStack(spacing: 14) {
                dateNavigatorBar
                heroProgressCard

                HStack {
                    Text("Amalan Harian")
                        .font(.system(size: 17, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Spacer()
                }
                .padding(.top, 4)

                VStack(spacing: 10) {
                    ForEach(HabitType.allCases) { habit in
                        HabitChecklistRow(
                            habit: habit,
                            isDone: viewModel.dailyEntry.isDone(habit),
                            onToggle: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    viewModel.toggleHabit(habit)
                                }
                            }
                        )
                    }
                }

                ngajiProgressCard
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
        .navigationTitle("Mutabaah Harian")
        .navigationBarTitleDisplayMode(.inline)
        .alert("Halaman Ngaji Hari Ini", isPresented: $showNgajiAlert) {
            TextField("Jumlah halaman", text: $ngajiInputText)
                .keyboardType(.numberPad)
            Button("Batal", role: .cancel) {}
            Button("Simpan") {
                let parsed = Int(ngajiInputText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 0
                viewModel.setNgajiPages(max(0, parsed))
            }
        } message: {
            Text("Masukkan jumlah halaman yang sudah dibaca hari ini (target harian: \(NGAJI_TARGET_PAGES) halaman).")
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
        let percent = entry.progressPercent
        let statusText: String = {
            if entry.isAllCompleted {
                return "Alhamdulillah, semua target hari ini tuntas!"
            } else if entry.completedCount >= 4 {
                return "MasyaAllah, tinggal sedikit lagi tuntas."
            } else if entry.completedCount >= 1 {
                return "Bismillah, teruskan langkah kebaikan."
            } else if isToday {
                return "Bismillah, awali hari dengan amalan terbaik."
            } else {
                return "Belum ada catatan ibadah di tanggal ini."
            }
        }()

        return HStack(spacing: 18) {
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.22), lineWidth: 9)
                Circle()
                    .trim(from: 0, to: entry.progressFraction)
                    .stroke(
                        MutabaahPalette.goldHighlight,
                        style: StrokeStyle(lineWidth: 9, lineCap: .round)
                    )
                    .rotationEffect(.degrees(-90))
                    .animation(.easeOut(duration: 0.45), value: entry.progressFraction)
                Text("\(percent)%")
                    .font(.system(size: 20, weight: .heavy))
                    .foregroundStyle(.white)
            }
            .frame(width: 84, height: 84)

            VStack(alignment: .leading, spacing: 6) {
                Text("\(entry.completedCount) dari \(TOTAL_DAILY_ITEMS) amalan tuntas")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(.white)

                Text(statusText)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.white.opacity(0.88))
                    .fixedSize(horizontal: false, vertical: true)

                HStack(spacing: 5) {
                    Image(systemName: "flame.fill")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.goldHighlight)
                    Text(
                        viewModel.currentStreak > 0
                            ? "Istiqomah \(viewModel.currentStreak) hari"
                            : "Mulai streak hari ini"
                    )
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(.white)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.white.opacity(0.16), in: Capsule())
                .padding(.top, 2)
            }

            Spacer(minLength: 0)
        }
        .padding(20)
        .background(
            LinearGradient(
                colors: [MutabaahPalette.emeraldDark, MutabaahPalette.emeraldPrimary, MutabaahPalette.emeraldLight],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            ),
            in: RoundedRectangle(cornerRadius: 24)
        )
    }

    private var ngajiProgressCard: some View {
        let pages = viewModel.dailyEntry.safeNgajiPages
        let isDone = viewModel.dailyEntry.isNgajiDone
        let remaining = max(0, NGAJI_TARGET_PAGES - pages)
        let extra = max(0, pages - NGAJI_TARGET_PAGES)

        let subtitle: String = {
            if extra > 0 {
                return "Target tercapai (+\(extra) halaman ekstra)"
            } else if isDone {
                return "Alhamdulillah target \(NGAJI_TARGET_PAGES) halaman tercapai"
            } else {
                return "Target \(NGAJI_TARGET_PAGES) halaman • kurang \(remaining) halaman"
            }
        }()

        return VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(MutabaahPalette.emeraldPrimary.opacity(0.14))
                        .frame(width: 42, height: 42)
                    Image(systemName: "book.closed.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.emeraldPrimary)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text("Ngaji Al-Qur'an")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(isDone ? MutabaahPalette.doneText : MutabaahPalette.inkMuted)
                }

                Spacer(minLength: 4)

                Text("\(pages) / \(NGAJI_TARGET_PAGES) hal")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(isDone ? .white : MutabaahPalette.goldAccent)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(
                        isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.goldAccent.opacity(0.18),
                        in: Capsule()
                    )
            }

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(MutabaahPalette.mutedSurface)
                    Capsule()
                        .fill(MutabaahPalette.emeraldPrimary)
                        .frame(width: max(0, geo.size.width * viewModel.dailyEntry.ngajiFraction))
                        .animation(.easeOut(duration: 0.35), value: viewModel.dailyEntry.ngajiFraction)
                }
            }
            .frame(height: 10)

            HStack(spacing: 8) {
                Button {
                    viewModel.adjustNgaji(by: -1)
                } label: {
                    Text("-1")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(pages > 0 ? MutabaahPalette.inkPrimary : MutabaahPalette.inkMuted.opacity(0.4))
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(MutabaahPalette.outlineSoft, lineWidth: 1)
                        )
                }
                .disabled(pages == 0)

                Button {
                    viewModel.adjustNgaji(by: 1)
                } label: {
                    Text("+1")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MutabaahPalette.doneText)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(MutabaahPalette.doneContainer, in: RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    viewModel.adjustNgaji(by: 2)
                } label: {
                    Text("+2")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(MutabaahPalette.emeraldPrimary, in: RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    viewModel.adjustNgaji(by: 5)
                } label: {
                    Text("+5")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 38)
                        .background(MutabaahPalette.emeraldDark, in: RoundedRectangle(cornerRadius: 12))
                }

                Button {
                    ngajiInputText = "\(pages)"
                    showNgajiAlert = true
                } label: {
                    Image(systemName: "pencil")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MutabaahPalette.emeraldPrimary)
                        .frame(width: 42, height: 38)
                        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 12))
                        .overlay(
                            RoundedRectangle(cornerRadius: 12)
                                .stroke(MutabaahPalette.outlineSoft, lineWidth: 1)
                        )
                }
            }
        }
        .padding(16)
        .background(
            isDone ? MutabaahPalette.doneContainer : MutabaahPalette.cardBg,
            in: RoundedRectangle(cornerRadius: 20)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .stroke(
                    isDone ? MutabaahPalette.emeraldPrimary.opacity(0.55) : MutabaahPalette.outlineSoft.opacity(0.8),
                    lineWidth: 1
                )
        )
    }
}

private struct HabitChecklistRow: View {
    let habit: HabitType
    let isDone: Bool
    let onToggle: () -> Void

    var body: some View {
        Button(action: onToggle) {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(
                            isDone
                                ? MutabaahPalette.emeraldPrimary.opacity(0.15)
                                : MutabaahPalette.mutedSurface
                        )
                        .frame(width: 42, height: 42)
                    Image(systemName: habit.sfSymbol)
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(isDone ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(habit.label)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Text(habit.subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }

                Spacer()

                Image(systemName: isDone ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 26))
                    .foregroundStyle(
                        isDone
                            ? MutabaahPalette.emeraldPrimary
                            : MutabaahPalette.inkMuted.opacity(0.5)
                    )
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 13)
            .background(
                isDone ? MutabaahPalette.doneContainer : MutabaahPalette.cardBg,
                in: RoundedRectangle(cornerRadius: 18)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(
                        isDone ? MutabaahPalette.emeraldPrimary.opacity(0.55) : MutabaahPalette.outlineSoft.opacity(0.8),
                        lineWidth: 1
                    )
            )
        }
        .buttonStyle(.plain)
    }
}
