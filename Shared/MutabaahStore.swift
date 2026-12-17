import Foundation
#if canImport(WidgetKit)
import WidgetKit
#endif

public extension Notification.Name {
    static let mutabaahDidChange = Notification.Name("com.mutabaah.harian.didChange")
}

/// Shared persistence store backed by App Group UserDefaults so both the main app
/// and the Home Screen Widget Extension stay synchronized.
public final class MutabaahStore {
    public static let appGroupID = "group.com.mutabaah.harian"
    private static let storageKey = "mutabaah_daily_records_v1"

    public static let shared = MutabaahStore()

    private let lock = NSLock()
    private let defaults: UserDefaults

    public init(defaults: UserDefaults? = nil) {
        self.defaults = defaults
            ?? UserDefaults(suiteName: MutabaahStore.appGroupID)
            ?? .standard
    }

    public func entry(for date: Date) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        lock.lock()
        defer { lock.unlock() }
        let all = loadAllLocked()
        return all[key] ?? DailyMutabaah.empty(dateKey: key)
    }

    public func entriesMap() -> [String: DailyMutabaah] {
        lock.lock()
        defer { lock.unlock() }
        return loadAllLocked()
    }

    public func completedDateKeys(upTo maxDate: Date) -> Set<String> {
        let maxKey = MutabaahDate.dateKey(from: maxDate)
        lock.lock()
        defer { lock.unlock() }
        let all = loadAllLocked()
        return Set(
            all.values
                .filter { $0.dateKey <= maxKey && $0.isAllCompleted }
                .map { $0.dateKey }
        )
    }

    @discardableResult
    public func toggleHabit(date: Date, habit: HabitType) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        let updated: DailyMutabaah = lock.withLock {
            var all = loadAllLocked()
            let current = all[key] ?? DailyMutabaah.empty(dateKey: key)
            let next = current.toggling(habit)
            all[key] = next
            saveAllLocked(all)
            return next
        }
        notifyChanged()
        return updated
    }

    @discardableResult
    public func adjustNgaji(date: Date, delta: Int) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        let updated: DailyMutabaah = lock.withLock {
            var all = loadAllLocked()
            let current = all[key] ?? DailyMutabaah.empty(dateKey: key)
            let next = current.withNgajiPages(max(0, current.safeNgajiPages + delta))
            all[key] = next
            saveAllLocked(all)
            return next
        }
        notifyChanged()
        return updated
    }

    @discardableResult
    public func setNgajiPages(date: Date, pages: Int) -> DailyMutabaah {
        let key = MutabaahDate.dateKey(from: date)
        let updated: DailyMutabaah = lock.withLock {
            var all = loadAllLocked()
            let current = all[key] ?? DailyMutabaah.empty(dateKey: key)
            let next = current.withNgajiPages(max(0, pages))
            all[key] = next
            saveAllLocked(all)
            return next
        }
        notifyChanged()
        return updated
    }

    private func loadAllLocked() -> [String: DailyMutabaah] {
        guard let data = defaults.data(forKey: Self.storageKey) else {
            return [:]
        }
        return (try? JSONDecoder().decode([String: DailyMutabaah].self, from: data)) ?? [:]
    }

    private func saveAllLocked(_ map: [String: DailyMutabaah]) {
        if let data = try? JSONEncoder().encode(map) {
            defaults.set(data, forKey: Self.storageKey)
        }
    }

    private func notifyChanged() {
        NotificationCenter.default.post(name: .mutabaahDidChange, object: nil)
        #if canImport(WidgetKit)
        WidgetCenter.shared.reloadAllTimelines()
        #endif
    }
}
