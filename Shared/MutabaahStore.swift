import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

public extension Notification.Name {
    static let mutabaahDidChange = Notification.Name("com.mutabaah.harian.didChange")
}

/// Shared persistence store supporting both App Group builds (with WidgetKit)
/// and Sideload-safe builds (no App Group entitlement, falls back cleanly to `.standard`).
/// Includes automatic lossless migration from v1 (`mutabaah_daily_records_v1`) to v2.
public final class MutabaahStore {
    public static let appGroupID = "group.com.mutabaah.harian"
    private static let legacyV1Key = "mutabaah_daily_records_v1"
    private static let habitsKey = "mutabaah_habits_v2"
    private static let logsKey = "mutabaah_logs_v2"

    public static let shared = MutabaahStore()

    private let lock = NSLock()
    private let defaults: UserDefaults

    public init(defaults: UserDefaults? = nil) {
        if let provided = defaults {
            self.defaults = provided
        } else if FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: MutabaahStore.appGroupID) != nil,
                  let groupDefaults = UserDefaults(suiteName: MutabaahStore.appGroupID) {
            self.defaults = groupDefaults
        } else {
            self.defaults = .standard
        }
        migrateIfNeeded()
    }

    private func migrateIfNeeded() {
        lock.withLock {
            if defaults.data(forKey: Self.habitsKey) == nil {
                saveHabitsLocked(defaultHabits())
            }
            if defaults.data(forKey: Self.logsKey) == nil {
                var migrated: [String: [String: Int]] = [:]
                if let legacyData = defaults.data(forKey: Self.legacyV1Key),
                   let legacyRecords = try? JSONDecoder().decode([String: LegacyDailyMutabaahV1].self, from: legacyData) {
                    for (dateKey, rec) in legacyRecords {
                        var dayMap: [String: Int] = [:]
                        if rec.tahajud { dayMap["tahajud"] = 1 }
                        if rec.matsurotPagi { dayMap["matsurot_pagi"] = 1 }
                        if rec.sedekahSubuh { dayMap["sedekah_subuh"] = 1 }
                        if rec.dhuha { dayMap["dhuha"] = 1 }
                        if rec.matsurotPetang { dayMap["matsurot_petang"] = 1 }
                        if rec.ngajiPages > 0 { dayMap["ngaji"] = rec.ngajiPages }
                        if !dayMap.isEmpty {
                            migrated[dateKey] = dayMap
                        }
                    }
                }
                saveLogsLocked(migrated)
            }
        }
    }

    public func activeHabits() -> [HabitItem] {
        lock.withLock {
            loadActiveHabitsLocked()
        }
    }

    @discardableResult
    public func addHabit(
        name: String,
        subtitle: String,
        type: HabitTrackingType,
        targetValue: Int,
        unit: String,
        iconKey: String
    ) -> HabitItem {
        let cleanedName = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let item: HabitItem = lock.withLock {
            var all = loadAllHabitsLocked()
            let nextOrder = (all.filter(\.isActive).map(\.sortOrder).max() ?? -1) + 1
            let newItem = HabitItem(
                id: "custom_\(UUID().uuidString.prefix(8).lowercased())",
                name: cleanedName,
                subtitle: subtitle.trimmingCharacters(in: .whitespacesAndNewlines),
                type: type,
                targetValue: type == .checkbox ? 1 : max(1, targetValue),
                unit: type == .counter ? unit.trimmingCharacters(in: .whitespacesAndNewlines) : "",
                iconKey: iconKey.isEmpty ? "check" : iconKey,
                sortOrder: nextOrder,
                isActive: true
            )
            all.append(newItem)
            saveHabitsLocked(all)
            return newItem
        }
        notifyChanged()
        return item
    }

    public func updateHabit(_ habit: HabitItem) {
        guard !habit.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        lock.withLock {
            var all = loadAllHabitsLocked()
            if let idx = all.firstIndex(where: { $0.id == habit.id }) {
                var sanitized = habit
                sanitized.name = habit.name.trimmingCharacters(in: .whitespacesAndNewlines)
                sanitized.subtitle = habit.subtitle.trimmingCharacters(in: .whitespacesAndNewlines)
                sanitized.targetValue = habit.type == .checkbox ? 1 : max(1, habit.targetValue)
                sanitized.unit = habit.type == .counter ? habit.displayUnit : ""
                all[idx] = sanitized
                saveHabitsLocked(all)
            }
        }
        notifyChanged()
    }

    @discardableResult
    public func deleteHabit(id: String) -> Bool {
        let deleted: Bool = lock.withLock {
            var all = loadAllHabitsLocked()
            let activeCount = all.filter(\.isActive).count
            guard activeCount > 1, let idx = all.firstIndex(where: { $0.id == id }) else {
                return false
            }
            all[idx].isActive = false
            saveHabitsLocked(all)
            return true
        }
        if deleted {
            notifyChanged()
        }
        return deleted
    }

    public func moveHabit(id: String, direction: Int) {
        let changed: Bool = lock.withLock {
            var all = loadAllHabitsLocked()
            var active = all.filter(\.isActive).sorted { $0.sortOrder < $1.sortOrder }
            guard let index = active.firstIndex(where: { $0.id == id }) else { return false }
            let targetIndex = direction < 0 ? index - 1 : index + 1
            guard active.indices.contains(targetIndex) else { return false }
            let moved = active.remove(at: index)
            active.insert(moved, at: targetIndex)
            for (newOrder, item) in active.enumerated() {
                if let idx = all.firstIndex(where: { $0.id == item.id }) {
                    all[idx].sortOrder = newOrder
                }
            }
            saveHabitsLocked(all)
            return true
        }
        if changed {
            notifyChanged()
        }
    }

    public func resetHabitsToDefault() {
        lock.withLock {
            var all = loadAllHabitsLocked()
            for idx in all.indices {
                all[idx].isActive = false
            }
            for def in defaultHabits() {
                if let existingIdx = all.firstIndex(where: { $0.id == def.id }) {
                    all[existingIdx] = def
                } else {
                    all.append(def)
                }
            }
            saveHabitsLocked(all)
        }
        notifyChanged()
    }

    public func entry(for date: Date) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        return lock.withLock {
            let habits = loadActiveHabitsLocked()
            let logs = loadLogsLocked()
            return DailyMutabaah(dateKey: key, habits: habits, values: logs[key] ?? [:])
        }
    }

    public func entriesMap() -> [String: DailyMutabaah] {
        lock.withLock {
            let habits = loadActiveHabitsLocked()
            let logs = loadLogsLocked()
            return logs.reduce(into: [:]) { acc, pair in
                acc[pair.key] = DailyMutabaah(dateKey: pair.key, habits: habits, values: pair.value)
            }
        }
    }

    public func completedDateKeys(upTo maxDate: Date) -> Set<String> {
        let maxKey = MutabaahDate.dateKey(from: maxDate)
        return lock.withLock {
            let habits = loadActiveHabitsLocked()
            guard !habits.isEmpty else { return [] }
            let logs = loadLogsLocked()
            var result: Set<String> = []
            for (dateKey, dayMap) in logs where dateKey <= maxKey {
                if habits.allSatisfy({ (dayMap[$0.id] ?? 0) >= $0.safeTarget }) {
                    result.insert(dateKey)
                }
            }
            return result
        }
    }

    @discardableResult
    public func toggleHabit(date: Date, habitId: String) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        let updated: DailyMutabaah = lock.withLock {
            let habits = loadActiveHabitsLocked()
            var logs = loadLogsLocked()
            let current = DailyMutabaah(dateKey: key, habits: habits, values: logs[key] ?? [:])
            guard let habit = habits.first(where: { $0.id == habitId }) else { return current }
            let next = current.toggling(habit)
            if next.values.isEmpty {
                logs.removeValue(forKey: key)
            } else {
                logs[key] = next.values
            }
            saveLogsLocked(logs)
            return next
        }
        notifyChanged()
        return updated
    }

    @discardableResult
    public func adjustHabitValue(date: Date, habitId: String, delta: Int) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        let updated: DailyMutabaah = lock.withLock {
            let habits = loadActiveHabitsLocked()
            var logs = loadLogsLocked()
            let current = DailyMutabaah(dateKey: key, habits: habits, values: logs[key] ?? [:])
            let nextVal = max(0, current.value(for: habitId) + delta)
            let next = current.withValue(nextVal, for: habitId)
            if next.values.isEmpty {
                logs.removeValue(forKey: key)
            } else {
                logs[key] = next.values
            }
            saveLogsLocked(logs)
            return next
        }
        notifyChanged()
        return updated
    }

    @discardableResult
    public func setHabitValue(date: Date, habitId: String, value: Int) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        let updated: DailyMutabaah = lock.withLock {
            let habits = loadActiveHabitsLocked()
            var logs = loadLogsLocked()
            let current = DailyMutabaah(dateKey: key, habits: habits, values: logs[key] ?? [:])
            let next = current.withValue(max(0, value), for: habitId)
            if next.values.isEmpty {
                logs.removeValue(forKey: key)
            } else {
                logs[key] = next.values
            }
            saveLogsLocked(logs)
            return next
        }
        notifyChanged()
        return updated
    }

    private func loadAllHabitsLocked() -> [HabitItem] {
        guard let data = defaults.data(forKey: Self.habitsKey),
              let decoded = try? JSONDecoder().decode([HabitItem].self, from: data) else {
            return defaultHabits()
        }
        return decoded
    }

    private func loadActiveHabitsLocked() -> [HabitItem] {
        loadAllHabitsLocked()
            .filter(\.isActive)
            .sorted { $0.sortOrder < $1.sortOrder }
    }

    private func saveHabitsLocked(_ habits: [HabitItem]) {
        if let data = try? JSONEncoder().encode(habits) {
            defaults.set(data, forKey: Self.habitsKey)
        }
    }

    private func loadLogsLocked() -> [String: [String: Int]] {
        guard let data = defaults.data(forKey: Self.logsKey),
              let decoded = try? JSONDecoder().decode([String: [String: Int]].self, from: data) else {
            return [:]
        }
        return decoded
    }

    private func saveLogsLocked(_ logs: [String: [String: Int]]) {
        if let data = try? JSONEncoder().encode(logs) {
            defaults.set(data, forKey: Self.logsKey)
        }
    }

    private func notifyChanged() {
        NotificationCenter.default.post(name: .mutabaahDidChange, object: nil)
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }
}
