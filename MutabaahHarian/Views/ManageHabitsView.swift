import SwiftUI

struct ManageHabitsView: View {
    @ObservedObject var viewModel: MutabaahViewModel

    @State private var showAddSheet = false
    @State private var editingHabit: HabitItem?
    @State private var deletingHabit: HabitItem?
    @State private var showResetConfirm = false

    private var availableSuggestions: [HabitItem] {
        let existing = Set(viewModel.activeHabits.map { $0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() })
        return PRESET_HABIT_SUGGESTIONS.filter { !existing.contains($0.name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()) }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text("Sesuaikan Daftar Mutabaahmu")
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MutabaahPalette.doneText)
                    Text("Tambah, ubah, hapus, atau atur urutan amalan. Perubahan otomatis sinkron ke halaman Hari Ini dan Rapot.")
                        .font(.system(size: 12))
                        .foregroundStyle(MutabaahPalette.inkMuted)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(14)
                .background(MutabaahPalette.doneContainer.opacity(0.65), in: RoundedRectangle(cornerRadius: 16))
                .overlay(
                    RoundedRectangle(cornerRadius: 16)
                        .stroke(MutabaahPalette.emeraldPrimary.opacity(0.25), lineWidth: 1)
                )

                HStack {
                    Text("Amalan Aktif (\(viewModel.activeHabits.count))")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                    Spacer()
                    if viewModel.activeHabits.count <= 1 {
                        Text("Minimal 1 aktif")
                            .font(.system(size: 11))
                            .foregroundStyle(MutabaahPalette.inkMuted)
                    }
                }
                .padding(.top, 4)

                VStack(spacing: 10) {
                    ForEach(Array(viewModel.activeHabits.enumerated()), id: \.element.id) { index, habit in
                        editableHabitCard(habit: habit, index: index, total: viewModel.activeHabits.count)
                    }
                }

                if !availableSuggestions.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Saran Amalan Cepat")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(MutabaahPalette.inkPrimary)
                        Text("Ketuk untuk langsung menambahkan ke daftar mutabaah harianmu")
                            .font(.system(size: 12))
                            .foregroundStyle(MutabaahPalette.inkMuted)

                        LazyVGrid(columns: [GridItem(.adaptive(minimum: 145), spacing: 8)], spacing: 8) {
                            ForEach(availableSuggestions) { preset in
                                Button {
                                    viewModel.addHabit(
                                        name: preset.name,
                                        subtitle: preset.subtitle,
                                        type: preset.type,
                                        targetValue: preset.safeTarget,
                                        unit: preset.displayUnit,
                                        iconKey: preset.iconKey
                                    )
                                } label: {
                                    HStack(spacing: 5) {
                                        Image(systemName: "plus")
                                            .font(.system(size: 11, weight: .bold))
                                            .foregroundStyle(MutabaahPalette.emeraldPrimary)
                                        Text(preset.name)
                                            .font(.system(size: 12, weight: .semibold))
                                            .foregroundStyle(MutabaahPalette.inkPrimary)
                                            .lineLimit(1)
                                        Spacer(minLength: 0)
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 9)
                                    .background(MutabaahPalette.cardBg, in: Capsule())
                                    .overlay(Capsule().stroke(MutabaahPalette.outlineSoft, lineWidth: 1))
                                }
                                .buttonStyle(.plain)
                            }
                        }
                    }
                    .padding(.top, 8)
                }

                Button {
                    showResetConfirm = true
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "arrow.counterclockwise")
                            .font(.system(size: 13, weight: .semibold))
                        Text("Reset ke 6 Amalan Bawaan")
                            .font(.system(size: 13, weight: .semibold))
                    }
                    .foregroundStyle(MutabaahPalette.emeraldPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 14))
                    .overlay(RoundedRectangle(cornerRadius: 14).stroke(MutabaahPalette.outlineSoft, lineWidth: 1))
                }
                .padding(.top, 8)

                DeveloperCreditFooter()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(MutabaahPalette.alabasterBg.ignoresSafeArea())
        .navigationTitle("Atur Amalan")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    showAddSheet = true
                } label: {
                    Image(systemName: "plus.circle.fill")
                        .font(.system(size: 20))
                        .foregroundStyle(MutabaahPalette.emeraldPrimary)
                }
            }
        }
        .sheet(isPresented: $showAddSheet) {
            HabitEditorSheet(title: "Tambah Amalan Baru", initialHabit: nil) { name, subtitle, type, target, unit, iconKey in
                viewModel.addHabit(
                    name: name,
                    subtitle: subtitle,
                    type: type,
                    targetValue: target,
                    unit: unit,
                    iconKey: iconKey
                )
            }
        }
        .sheet(item: $editingHabit) { habit in
            HabitEditorSheet(title: "Edit Amalan", initialHabit: habit) { name, subtitle, type, target, unit, iconKey in
                var updated = habit
                updated.name = name
                updated.subtitle = subtitle
                updated.type = type
                updated.targetValue = target
                updated.unit = unit
                updated.iconKey = iconKey
                viewModel.updateHabit(updated)
            }
        }
        .alert(
            "Hapus Amalan?",
            isPresented: Binding(
                get: { deletingHabit != nil },
                set: { if !$0 { deletingHabit = nil } }
            )
        ) {
            Button("Batal", role: .cancel) { deletingHabit = nil }
            Button("Hapus", role: .destructive) {
                if let h = deletingHabit { viewModel.deleteHabit(id: h.id) }
                deletingHabit = nil
            }
        } message: {
            Text("\"\(deletingHabit?.name ?? "")\" akan dihapus dari daftar harian. Riwayat catatan lama tetap tersimpan aman.")
        }
        .alert("Reset ke Bawaan?", isPresented: $showResetConfirm) {
            Button("Batal", role: .cancel) {}
            Button("Reset") { viewModel.resetHabitsToDefault() }
        } message: {
            Text("Daftar aktif akan dikembalikan ke 6 amalan bawaan. Riwayat lama tetap aman.")
        }
    }

    private func editableHabitCard(habit: HabitItem, index: Int, total: Int) -> some View {
        let badgeColor = habit.type == .counter ? MutabaahPalette.goldAccent : MutabaahPalette.emeraldPrimary

        return VStack(spacing: 8) {
            HStack(spacing: 12) {
                ZStack {
                    Circle()
                        .fill(badgeColor.opacity(0.14))
                        .frame(width: 40, height: 40)
                    Image(systemName: habit.sfSymbol)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(badgeColor)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(habit.name)
                        .font(.system(size: 14, weight: .bold))
                        .foregroundStyle(MutabaahPalette.inkPrimary)
                        .lineLimit(1)
                    if !habit.subtitle.isEmpty {
                        Text(habit.subtitle)
                            .font(.system(size: 11.5))
                            .foregroundStyle(MutabaahPalette.inkMuted)
                            .lineLimit(1)
                    }
                    Text(habit.shortTypeBadge)
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(badgeColor)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(badgeColor.opacity(0.14), in: Capsule())
                }

                Spacer()

                VStack(spacing: 2) {
                    Button {
                        viewModel.moveHabitUp(id: habit.id)
                    } label: {
                        Image(systemName: "chevron.up")
                            .font(.system(size: 12, weight: .bold))
                            .frame(width: 28, height: 24)
                    }
                    .disabled(index == 0)

                    Button {
                        viewModel.moveHabitDown(id: habit.id)
                    } label: {
                        Image(systemName: "chevron.down")
                            .font(.system(size: 12, weight: .bold))
                            .frame(width: 28, height: 24)
                    }
                    .disabled(index >= total - 1)
                }
                .foregroundStyle(MutabaahPalette.inkPrimary)
            }

            Divider().overlay(MutabaahPalette.outlineSoft.opacity(0.5))

            HStack(spacing: 16) {
                Spacer()
                Button {
                    editingHabit = habit
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "pencil")
                        Text("Edit")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(MutabaahPalette.emeraldPrimary)
                }

                Button(role: .destructive) {
                    deletingHabit = habit
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "trash")
                        Text("Hapus")
                    }
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(total > 1 ? .red : MutabaahPalette.inkMuted.opacity(0.4))
                }
                .disabled(total <= 1)
            }
        }
        .padding(12)
        .background(MutabaahPalette.cardBg, in: RoundedRectangle(cornerRadius: 18))
        .overlay(
            RoundedRectangle(cornerRadius: 18)
                .stroke(MutabaahPalette.outlineSoft.opacity(0.8), lineWidth: 1)
        )
    }
}

private struct HabitEditorSheet: View {
    @Environment(\.dismiss) private var dismiss

    let title: String
    let initialHabit: HabitItem?
    let onSave: (String, String, HabitTrackingType, Int, String, String) -> Void

    @State private var name: String = ""
    @State private var subtitle: String = ""
    @State private var type: HabitTrackingType = .checkbox
    @State private var targetText: String = "10"
    @State private var unit: String = "hal"
    @State private var iconKey: String = "check"

    var body: some View {
        NavigationStack {
            Form {
                Section("Detail Amalan") {
                    TextField("Nama Amalan (cth. Sholat Rawatib)", text: $name)
                    TextField("Catatan singkat (opsional)", text: $subtitle)
                }

                Section("Tipe Target") {
                    Picker("Tipe", selection: $type) {
                        Text("Centang (Ya/Tidak)").tag(HabitTrackingType.checkbox)
                        Text("Target Angka").tag(HabitTrackingType.counter)
                    }
                    .pickerStyle(.segmented)

                    if type == .counter {
                        HStack {
                            TextField("Target", text: $targetText)
                                .keyboardType(.numberPad)
                            TextField("Satuan (hal / kali)", text: $unit)
                        }
                    }
                }

                Section("Pilih Ikon") {
                    LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 6), spacing: 10) {
                        ForEach(HABIT_ICON_OPTIONS) { option in
                            let selected = option.key == iconKey
                            Button {
                                iconKey = option.key
                            } label: {
                                ZStack {
                                    Circle()
                                        .fill(selected ? MutabaahPalette.emeraldPrimary.opacity(0.18) : MutabaahPalette.mutedSurface)
                                        .frame(width: 40, height: 40)
                                    Image(systemName: option.sfSymbol)
                                        .font(.system(size: 16, weight: .semibold))
                                        .foregroundStyle(selected ? MutabaahPalette.emeraldPrimary : MutabaahPalette.inkMuted)
                                }
                                .overlay(
                                    Circle()
                                        .stroke(selected ? MutabaahPalette.emeraldPrimary : Color.clear, lineWidth: 2)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Batal") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(initialHabit == nil ? "Tambah" : "Simpan") {
                        let cleaned = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !cleaned.isEmpty else { return }
                        let parsedTarget = max(1, Int(targetText.trimmingCharacters(in: .whitespacesAndNewlines)) ?? 1)
                        onSave(
                            cleaned,
                            subtitle.trimmingCharacters(in: .whitespacesAndNewlines),
                            type,
                            type == .counter ? parsedTarget : 1,
                            type == .counter ? unit.trimmingCharacters(in: .whitespacesAndNewlines) : "",
                            iconKey
                        )
                        dismiss()
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .fontWeight(.bold)
                }
            }
            .onAppear {
                if let h = initialHabit {
                    name = h.name
                    subtitle = h.subtitle
                    type = h.type
                    targetText = String(h.safeTarget)
                    unit = h.unit
                    iconKey = h.iconKey
                }
            }
        }
    }
}
