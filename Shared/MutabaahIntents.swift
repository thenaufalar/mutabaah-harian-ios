import AppIntents
import Foundation

@available(iOS 17.0, *)
public struct ToggleHabitIntent: AppIntent {
    public static var title: LocalizedStringResource = "Centang Amalan"
    public static var description = IntentDescription("Mengubah status selesai amalan harian.")

    @Parameter(title: "ID Amalan")
    public var habitId: String

    public init() {
        self.habitId = "tahajud"
    }

    public init(habitId: String) {
        self.habitId = habitId
    }

    public func perform() async throws -> some IntentResult {
        MutabaahStore.shared.toggleHabit(date: Date(), habitId: habitId)
        return .result()
    }
}

@available(iOS 17.0, *)
public struct AdjustCounterIntent: AppIntent {
    public static var title: LocalizedStringResource = "Ubah Target Angka"
    public static var description = IntentDescription("Menambah atau mengurangi jumlah capaian amalan hari ini.")

    @Parameter(title: "ID Amalan")
    public var habitId: String

    @Parameter(title: "Perubahan")
    public var delta: Int

    public init() {
        self.habitId = "ngaji"
        self.delta = 1
    }

    public init(habitId: String, delta: Int) {
        self.habitId = habitId
        self.delta = delta
    }

    public func perform() async throws -> some IntentResult {
        MutabaahStore.shared.adjustHabitValue(date: Date(), habitId: habitId, delta: delta)
        return .result()
    }
}
