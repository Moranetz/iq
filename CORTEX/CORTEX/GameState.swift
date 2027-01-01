import SwiftUI

@Observable
final class GameState {
    var screen: Screen = .home
    var filterType: String = "all"

    // This game
    var deck: [Round] = []
    var roundIndex = 0
    var feedback: Bool? // nil until the question is answered
    var streak = 0
    var bestStreak = 0
    var xp = 0
    var eggs = 5
    var hearts = 5 // eggs that haven't hatched
    var isDone = false
    var conceptsLearned: [String] = []
    var totalCorrect = 0
    var totalAttempted = 0

    // Lifetime / persistence
    var lifetimeXP: Int = 0
    var lifetimeBestStreak: Int = 0
    var allConceptsLearned: [String] = []
    var dailyStreak: Int = 0
    var lastPlayedDate: Date? = nil
    var gamesCompleted: Int = 0

    // Daily challenge
    var isDailyChallenge: Bool = false
    var dailyChallengeCompletedToday: Bool = false

    var currentRound: Round { deck[roundIndex] }
    var isLast: Bool { hearts == 0 || roundIndex + 1 >= deck.count }

    static let totalConceptCount = Set(allRounds.map(\.concept)).count

    enum Screen {
        case home, game
    }

    init() {
        loadFromDisk()
    }

    // MARK: - Persistence

    func loadFromDisk() {
        lifetimeXP = Persistence.lifetimeXP
        lifetimeBestStreak = Persistence.lifetimeBestStreak
        allConceptsLearned = Persistence.allConceptsLearned
        dailyStreak = Persistence.currentStreak
        lastPlayedDate = Persistence.lastPlayedDate
        gamesCompleted = Persistence.gamesCompleted
        dailyChallengeCompletedToday = Persistence.dailyChallengeCompletedToday
    }

    func saveToDisk() {
        Persistence.lifetimeXP = lifetimeXP
        Persistence.lifetimeBestStreak = lifetimeBestStreak
        Persistence.allConceptsLearned = allConceptsLearned
        Persistence.dailyStreak = dailyStreak
        Persistence.gamesCompleted = gamesCompleted
    }

    private func mergeSessionData() {
        lifetimeXP += xp
        lifetimeBestStreak = max(lifetimeBestStreak, bestStreak)
        for c in conceptsLearned {
            if !allConceptsLearned.contains(c) {
                allConceptsLearned.append(c)
            }
        }
        gamesCompleted += 1
        Persistence.updateDailyStreak()
        dailyStreak = Persistence.dailyStreak
        lastPlayedDate = Persistence.lastPlayedDate
    }

    // MARK: - Game flow

    func startGame(filter: String) {
        filterType = filter
        isDailyChallenge = false
        start(filter == "all" ? allRounds : allRounds.filter { $0.type.rawValue == filter }, most: 10, eggs: 5)
    }

    func startDailyChallenge() {
        filterType = "daily"
        isDailyChallenge = true
        start(allRounds, most: 5, eggs: 3)
    }

    private func start(_ pool: [Round], most: Int, eggs: Int) {
        deck = Array(pool.shuffled().prefix(most))
        self.eggs = eggs
        hearts = eggs
        roundIndex = 0
        feedback = nil
        streak = 0
        bestStreak = 0
        xp = 0
        isDone = false
        conceptsLearned = []
        totalCorrect = 0
        totalAttempted = 0
        screen = .game
    }

    func onResult(correct: Bool) {
        guard feedback == nil else { return }
        totalAttempted += 1
        feedback = correct
        if correct {
            streak += 1
            bestStreak = max(bestStreak, streak)
            totalCorrect += 1
            xp += 12 + min(streak, 7) * 6
            conceptsLearned.append(currentRound.concept)
            SoundManager.shared.ok(streak: streak)
            HapticsManager.shared.success()
        } else {
            streak = 0
            hearts -= 1
            SoundManager.shared.no()
            HapticsManager.shared.error()
        }
        UIAccessibility.post(notification: .announcement, argument: correct ? "Right" : "Wrong. A cobra hatched.")
    }

    func nextRound() {
        guard feedback != nil else { return }
        guard isLast else {
            roundIndex += 1
            feedback = nil
            return
        }
        isDone = true
        mergeSessionData()
        if isDailyChallenge {
            Persistence.completeDailyChallenge()
            dailyChallengeCompletedToday = true
        }
        saveToDisk()
    }

    /// A new game starts from zero. Carrying the points over would add them to the lifetime total twice.
    func playAgain() {
        if isDailyChallenge { startDailyChallenge() } else { startGame(filter: filterType) }
    }

    func goHome() {
        // Leaving before answering anything is not a game played.
        if screen == .game && !isDone && totalAttempted > 0 {
            // Save partial progress when leaving mid-game
            mergeSessionData()
            // One shot: leaving part-way uses it up
            if isDailyChallenge { Persistence.completeDailyChallenge() }
            saveToDisk()
        }
        screen = .home
        dailyChallengeCompletedToday = Persistence.dailyChallengeCompletedToday
    }
}
