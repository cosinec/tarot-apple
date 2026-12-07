import Foundation
import TarotKit

/// Crash-safe JSON persistence backed by `UserDefaults`, maintaining backward compatibility across upgrades.
public final class TarotPersistenceStore: @unchecked Sendable {
    private enum Keys {
        static let preferences = "io.cosine.tarot.v1.preferences"
        static let readings = "io.cosine.tarot.v1.readings"
        static let collection = "io.cosine.tarot.v1.collection"
        static let quizProgress = "io.cosine.tarot.v1.quizProgress"
    }

    private let defaults: UserDefaults
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    private let lock = NSLock()
    private let maxStoredReadings = 200

    public init(userDefaults: UserDefaults = .standard) {
        self.defaults = userDefaults
        let enc = JSONEncoder()
        enc.dateEncodingStrategy = .iso8601
        self.encoder = enc

        let dec = JSONDecoder()
        dec.dateDecodingStrategy = .iso8601
        self.decoder = dec
    }

    public func loadPreferences() -> TarotUserPreferences {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: Keys.preferences),
              let decoded = try? decoder.decode(TarotUserPreferences.self, from: data)
        else {
            return TarotUserPreferences()
        }
        return decoded
    }

    public func savePreferences(_ preferences: TarotUserPreferences) {
        lock.lock()
        defer { lock.unlock() }
        guard let data = try? encoder.encode(preferences) else { return }
        defaults.set(data, forKey: Keys.preferences)
    }

    public func loadReadings() -> [ReadingRecord] {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: Keys.readings),
              let decoded = try? decoder.decode([ReadingRecord].self, from: data)
        else {
            return []
        }
        return decoded
    }

    public func saveReadings(_ readings: [ReadingRecord]) {
        lock.lock()
        defer { lock.unlock() }
        let capped = Array(readings.prefix(maxStoredReadings))
        guard let data = try? encoder.encode(capped) else { return }
        defaults.set(data, forKey: Keys.readings)
    }

    public func loadCollection() -> CollectionSnapshot {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: Keys.collection),
              let decoded = try? decoder.decode(CollectionSnapshot.self, from: data)
        else {
            return CollectionSnapshot()
        }
        return decoded
    }

    public func saveCollection(_ snapshot: CollectionSnapshot) {
        lock.lock()
        defer { lock.unlock() }
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: Keys.collection)
    }

    public func loadQuizProgress() -> QuizProgressSnapshot {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: Keys.quizProgress),
              let decoded = try? decoder.decode(QuizProgressSnapshot.self, from: data)
        else {
            return QuizProgressSnapshot()
        }
        return decoded
    }

    public func saveQuizProgress(_ snapshot: QuizProgressSnapshot) {
        lock.lock()
        defer { lock.unlock() }
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: Keys.quizProgress)
    }

    /// Updates card unlock statistics and daily streak when a reading completes.
    public static func applyReading(
        _ reading: ReadingRecord,
        to snapshot: inout CollectionSnapshot,
        calendar: Calendar = .current
    ) {
        for drawn in reading.drawnCards {
            var entry = snapshot.unlockedByCardId[drawn.cardId] ?? CardUnlockRecord(
                cardId: drawn.cardId,
                firstDrawnAt: reading.createdAt,
                drawCount: 0,
                uprightCount: 0,
                reversedCount: 0
            )
            entry.drawCount += 1
            if drawn.orientation == .upright {
                entry.uprightCount += 1
            } else {
                entry.reversedCount += 1
            }
            snapshot.unlockedByCardId[drawn.cardId] = entry
        }

        let todayKey = TarotShuffleEngine.dayKey(for: reading.createdAt, calendar: calendar)
        guard snapshot.lastDailyDrawDayKey != todayKey else { return }

        if let prevKey = snapshot.lastDailyDrawDayKey,
           let yesterday = calendar.date(byAdding: .day, value: -1, to: reading.createdAt),
           TarotShuffleEngine.dayKey(for: yesterday, calendar: calendar) == prevKey
        {
            snapshot.dailyStreak += 1
        } else {
            snapshot.dailyStreak = 1
        }
        snapshot.lastDailyDrawDayKey = todayKey
    }
}
