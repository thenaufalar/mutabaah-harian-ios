import AppIntents
import Foundation

@available(iOS 17.0, *)
public struct ToggleHabitIntent: AppIntent {
    public static var title: LocalizedStringResource = "Centang Amalan"
    public static var description = IntentDescription("Mengubah status selesai amalan harian.")

    @Parameter(title: "Amalan")
    public var habitRawValue: String

    public init() {
        self.habitRawValue = HabitType.tahajud.rawValue
    }

    public init(habit: HabitType) {
        self.habitRawValue = habit.rawValue
    }

    public func perform() async throws -> some IntentResult {
        if let habit = HabitType(rawValue: habitRawValue) {
            MutabaahStore.shared.toggleHabit(date: Date(), habit: habit)
        }
        return .result()
    }
}

@available(iOS 17.0, *)
public struct AdjustNgajiIntent: AppIntent {
    public static var title: LocalizedStringResource = "Ubah Halaman Ngaji"
    public static var description = IntentDescription("Menambah atau mengurangi jumlah halaman ngaji hari ini.")

    @Parameter(title: "Perubahan Halaman")
    public var delta: Int

    public init() {
        self.delta = 1
    }

    public init(delta: Int) {
        self.delta = delta
    }

    public func perform() async throws -> some IntentResult {
        MutabaahStore.shared.adjustNgaji(date: Date(), delta: delta)
        return .result()
    }
}
