import Foundation

enum GolemMood: String, Codable, CaseIterable {
    case happy = "Happy"
    case neutral = "Neutral"
    case sad = "Sad"
    case sleeping = "Sleeping"
    case excited = "Excited"

    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .neutral: return "😐"
        case .sad: return "😢"
        case .sleeping: return "😴"
        case .excited: return "🤩"
        }
    }
//
    var message: String {
        switch self {
        case .happy:
            return "My stats aren't in the best shape, if you program for 2 hours I'll be better off"
        case .neutral:
            return "I could use some more commits today!"
        case .sad:
            return "It's been a while since your last commit..."
        case .sleeping:
            return "Zzz... Wake me up with some code!"
        case .excited:
            return "Wow! You're on fire today!"
        }
    }
}

struct GolemState: Codable {
    var mood: GolemMood
    var xp: Int
    var level: Int
    var healthPercentage: Double
    var lastFeedDate: Date?
    var streakDays: Int

    var healthDisplay: String {
        "\(Int(healthPercentage * 100))%"
    }

    static var initial: GolemState {
        GolemState(
            mood: .neutral,
            xp: 0,
            level: 1,
            healthPercentage: 0.5,
            lastFeedDate: nil,
            streakDays: 0
        )
    }

    mutating func feed(xpAmount: Int) {
        xp += xpAmount
        lastFeedDate = Date()

        let xpForNextLevel = level * 100
        if xp >= xpForNextLevel {
            level += 1
            xp -= xpForNextLevel
        }

        updateMood()
        updateHealth()
    }

    private mutating func updateMood() {
        if healthPercentage >= 0.8 {
            mood = .excited
        } else if healthPercentage >= 0.6 {
            mood = .happy
        } else if healthPercentage >= 0.4 {
            mood = .neutral
        } else if healthPercentage >= 0.2 {
            mood = .sad
        } else {
            mood = .sleeping
        }
    }

    private mutating func updateHealth() {
        guard let lastFeed = lastFeedDate else { return }
        let hoursSinceLastFeed = Date().timeIntervalSince(lastFeed) / 3600

        if hoursSinceLastFeed < 6 {
            healthPercentage = min(1.0, healthPercentage + 0.1)
        } else if hoursSinceLastFeed > 24 {
            healthPercentage = max(0.0, healthPercentage - 0.1)
        }
    }
}
