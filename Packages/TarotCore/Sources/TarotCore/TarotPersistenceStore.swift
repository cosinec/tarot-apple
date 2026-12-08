import Foundation
import TarotKit

/// Crash-safe JSON persistence backed by `UserDefaults`, maintaining backward compatibility across upgrades.
public final class TarotPersistenceStore: @unchecked Sendable {
    private enum Keys {
        static let preferences = "io.cosine.tarot.v1.preferences"
        static let readings = "io.cosine.tarot.v1.readings"
        static let collection = "io.cosine.tarot.v1.collection"
        static let quizProgress = "io.cosine.tarot.v1.quizProgress"
        static let welcomeAuthHandled = "io.cosine.tarot.v1.welcomeAuthHandled"

        static func readings(for accountId: String?) -> String {
            guard let accountId, !accountId.isEmpty else { return readings }
            return "io.cosine.tarot.v1.account.\(accountId).readings"
        }

        static func collection(for accountId: String?) -> String {
            guard let accountId, !accountId.isEmpty else { return collection }
            return "io.cosine.tarot.v1.account.\(accountId).collection"
        }

        static func quizProgress(for accountId: String?) -> String {
            guard let accountId, !accountId.isEmpty else { return quizProgress }
            return "io.cosine.tarot.v1.account.\(accountId).quizProgress"
        }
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

    public func hasHandledWelcomeAuthPrompt() -> Bool {
        lock.lock()
        defer { lock.unlock() }
        return defaults.bool(forKey: Keys.welcomeAuthHandled)
    }

    public func setHasHandledWelcomeAuthPrompt(_ handled: Bool) {
        lock.lock()
        defer { lock.unlock() }
        defaults.set(handled, forKey: Keys.welcomeAuthHandled)
    }

    public func loadReadings(accountId: String? = nil) -> [ReadingRecord] {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: Keys.readings(for: accountId)),
              let decoded = try? decoder.decode([ReadingRecord].self, from: data)
        else {
            return []
        }
        return decoded
    }

    public func saveReadings(_ readings: [ReadingRecord], accountId: String? = nil) {
        lock.lock()
        defer { lock.unlock() }
        let capped = Array(readings.prefix(maxStoredReadings))
        guard let data = try? encoder.encode(capped) else { return }
        defaults.set(data, forKey: Keys.readings(for: accountId))
    }

    public func loadCollection(accountId: String? = nil) -> CollectionSnapshot {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: Keys.collection(for: accountId)),
              let decoded = try? decoder.decode(CollectionSnapshot.self, from: data)
        else {
            return CollectionSnapshot()
        }
        return decoded
    }

    public func saveCollection(_ snapshot: CollectionSnapshot, accountId: String? = nil) {
        lock.lock()
        defer { lock.unlock() }
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: Keys.collection(for: accountId))
    }

    public func loadQuizProgress(accountId: String? = nil) -> QuizProgressSnapshot {
        lock.lock()
        defer { lock.unlock() }
        guard let data = defaults.data(forKey: Keys.quizProgress(for: accountId)),
              let decoded = try? decoder.decode(QuizProgressSnapshot.self, from: data)
        else {
            return QuizProgressSnapshot()
        }
        return decoded
    }

    public func saveQuizProgress(_ snapshot: QuizProgressSnapshot, accountId: String? = nil) {
        lock.lock()
        defer { lock.unlock() }
        guard let data = try? encoder.encode(snapshot) else { return }
        defaults.set(data, forKey: Keys.quizProgress(for: accountId))
    }

    /// Merges any temporary guest readings and unlocked Arcana into the signed-in account without duplicates.
    public func mergeGuestDataIntoAccount(
        accountId: String
    ) -> (readings: [ReadingRecord], collection: CollectionSnapshot, quizProgress: QuizProgressSnapshot) {
        lock.lock()
        defer { lock.unlock() }

        let guestReadings: [ReadingRecord] = {
            guard let data = defaults.data(forKey: Keys.readings),
                  let decoded = try? decoder.decode([ReadingRecord].self, from: data)
            else { return [] }
            return decoded
        }()

        let accountReadings: [ReadingRecord] = {
            guard let data = defaults.data(forKey: Keys.readings(for: accountId)),
                  let decoded = try? decoder.decode([ReadingRecord].self, from: data)
            else { return [] }
            return decoded
        }()

        var seenIds = Set<String>()
        var mergedReadings: [ReadingRecord] = []
        for item in (guestReadings + accountReadings).sorted(by: { $0.createdAt > $1.createdAt }) {
            if seenIds.insert(item.id).inserted {
                mergedReadings.append(item)
            }
        }
        let cappedReadings = Array(mergedReadings.prefix(maxStoredReadings))
        if let encodedReadings = try? encoder.encode(cappedReadings) {
            defaults.set(encodedReadings, forKey: Keys.readings(for: accountId))
        }

        let guestCollection: CollectionSnapshot = {
            guard let data = defaults.data(forKey: Keys.collection),
                  let decoded = try? decoder.decode(CollectionSnapshot.self, from: data)
            else { return CollectionSnapshot() }
            return decoded
        }()

        var mergedCollection: CollectionSnapshot = {
            guard let data = defaults.data(forKey: Keys.collection(for: accountId)),
                  let decoded = try? decoder.decode(CollectionSnapshot.self, from: data)
            else { return CollectionSnapshot() }
            return decoded
        }()

        for (cardId, guestEntry) in guestCollection.unlockedByCardId {
            if let existing = mergedCollection.unlockedByCardId[cardId] {
                mergedCollection.unlockedByCardId[cardId] = CardUnlockRecord(
                    cardId: cardId,
                    firstDrawnAt: min(existing.firstDrawnAt, guestEntry.firstDrawnAt),
                    drawCount: existing.drawCount + guestEntry.drawCount,
                    uprightCount: existing.uprightCount + guestEntry.uprightCount,
                    reversedCount: existing.reversedCount + guestEntry.reversedCount
                )
            } else {
                mergedCollection.unlockedByCardId[cardId] = guestEntry
            }
        }
        if guestCollection.dailyStreak > mergedCollection.dailyStreak {
            mergedCollection.dailyStreak = guestCollection.dailyStreak
            mergedCollection.lastDailyDrawDayKey = guestCollection.lastDailyDrawDayKey
        }
        if let encodedCollection = try? encoder.encode(mergedCollection) {
            defaults.set(encodedCollection, forKey: Keys.collection(for: accountId))
        }

        let guestQuiz: QuizProgressSnapshot = {
            guard let data = defaults.data(forKey: Keys.quizProgress),
                  let decoded = try? decoder.decode(QuizProgressSnapshot.self, from: data)
            else { return QuizProgressSnapshot() }
            return decoded
        }()

        var mergedQuiz: QuizProgressSnapshot = {
            guard let data = defaults.data(forKey: Keys.quizProgress(for: accountId)),
                  let decoded = try? decoder.decode(QuizProgressSnapshot.self, from: data)
            else { return QuizProgressSnapshot() }
            return decoded
        }()

        mergedQuiz.totalAnswered += guestQuiz.totalAnswered
        mergedQuiz.totalCorrect += guestQuiz.totalCorrect
        mergedQuiz.bestStreak = max(mergedQuiz.bestStreak, guestQuiz.bestStreak)
        mergedQuiz.currentStreak = max(mergedQuiz.currentStreak, guestQuiz.currentStreak)
        if let encodedQuiz = try? encoder.encode(mergedQuiz) {
            defaults.set(encodedQuiz, forKey: Keys.quizProgress(for: accountId))
        }

        // Clear guest scratchpad after migrating into the bound account
        defaults.removeObject(forKey: Keys.readings)
        defaults.removeObject(forKey: Keys.collection)
        defaults.removeObject(forKey: Keys.quizProgress)

        return (cappedReadings, mergedCollection, mergedQuiz)
    }

    /// Permanently deletes all stored readings, collection unlocks, and quiz progress for an account (`Guideline 5.1.1(v)`).
    public func purgeAccountData(accountId: String) {
        lock.lock()
        defer { lock.unlock() }
        defaults.removeObject(forKey: Keys.readings(for: accountId))
        defaults.removeObject(forKey: Keys.collection(for: accountId))
        defaults.removeObject(forKey: Keys.quizProgress(for: accountId))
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
