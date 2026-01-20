import CoreData
import Combine
import SwiftUI

final class CoreDataManager: ObservableObject {
    static let shared = CoreDataManager()

    let container: NSPersistentContainer
    var viewContext: NSManagedObjectContext {
        container.viewContext
    }

    private init() {
        container = NSPersistentContainer(name: "Gommit")

        container.loadPersistentStores { description, error in
            if let error = error {
                print("CoreData failed to load: \(error.localizedDescription)")
            }
        }

        container.viewContext.automaticallyMergesChangesFromParent = true
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }

    func save() {
        let context = container.viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                print("Error saving context: \(error.localizedDescription)")
            }
        }
    }

    // MARK: - User Operations

    func saveUser(_ user: GitHubUser) {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        fetchRequest.predicate = NSPredicate(format: "id == %d", user.id)

        do {
            let results = try context.fetch(fetchRequest)
            let entity = results.first ?? UserEntity(context: context)

            entity.id = Int64(user.id)
            entity.login = user.login
            entity.name = user.name
            entity.avatarUrl = user.avatarUrl
            entity.publicRepos = Int32(user.publicRepos)

            save()
        } catch {
            print("Error saving user: \(error.localizedDescription)")
        }
    }

    func fetchUser() -> UserEntity? {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        fetchRequest.fetchLimit = 1

        do {
            return try context.fetch(fetchRequest).first
        } catch {
            print("Error fetching user: \(error.localizedDescription)")
            return nil
        }
    }

    // MARK: - Golem State Operations

    func saveGolemState(_ state: GolemState) {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<GolemEntity> = GolemEntity.fetchRequest()

        do {
            let results = try context.fetch(fetchRequest)
            let entity = results.first ?? GolemEntity(context: context)

            entity.mood = state.mood.rawValue
            entity.xp = Int32(state.xp)
            entity.level = Int32(state.level)
            entity.healthPercentage = state.healthPercentage
            entity.lastFeedDate = state.lastFeedDate
            entity.streakDays = Int32(state.streakDays)

            save()
        } catch {
            print("Error saving golem state: \(error.localizedDescription)")
        }
    }

    func fetchGolemState() -> GolemState {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<GolemEntity> = GolemEntity.fetchRequest()
        fetchRequest.fetchLimit = 1

        do {
            if let entity = try context.fetch(fetchRequest).first {
                return GolemState(
                    mood: GolemMood(rawValue: entity.mood ?? "neutral") ?? .neutral,
                    xp: Int(entity.xp),
                    level: Int(entity.level),
                    healthPercentage: entity.healthPercentage,
                    lastFeedDate: entity.lastFeedDate,
                    streakDays: Int(entity.streakDays)
                )
            }
        } catch {
            print("Error fetching golem state: \(error.localizedDescription)")
        }

        return GolemState.initial
    }

    // MARK: - Activity Operations

    func saveActivity(_ activity: Activity) {
        let context = container.viewContext
        let entity = ActivityEntity(context: context)

        entity.id = activity.id
        entity.type = activity.type.rawValue
        entity.title = activity.title
        entity.activityDescription = activity.description
        entity.xpEarned = Int32(activity.xpEarned)
        entity.timestamp = activity.timestamp
        entity.repositoryName = activity.repositoryName

        save()
    }

    func fetchActivities(limit: Int = 20) -> [Activity] {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<ActivityEntity> = ActivityEntity.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "timestamp", ascending: false)]
        fetchRequest.fetchLimit = limit

        do {
            let entities = try context.fetch(fetchRequest)
            return entities.compactMap { entity -> Activity? in
                guard let id = entity.id,
                      let typeString = entity.type,
                      let type = Activity.ActivityType(rawValue: typeString),
                      let title = entity.title,
                      let description = entity.activityDescription,
                      let timestamp = entity.timestamp else {
                    return nil
                }

                return Activity(
                    id: id,
                    type: type,
                    title: title,
                    description: description,
                    xpEarned: Int(entity.xpEarned),
                    timestamp: timestamp,
                    repositoryName: entity.repositoryName
                )
            }
        } catch {
            print("Error fetching activities: \(error.localizedDescription)")
            return []
        }
    }

    // MARK: - Stats Operations

    func saveStats(_ stats: UserStats) {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<StatsEntity> = StatsEntity.fetchRequest()

        do {
            let results = try context.fetch(fetchRequest)
            let entity = results.first ?? StatsEntity(context: context)

            entity.totalCommits = Int32(stats.totalCommits)
            entity.totalXP = Int32(stats.totalXP)
            entity.coins = Int32(stats.coins)
            entity.lastCommitDate = stats.lastCommitDate
            entity.weeklyCommits = stats.weeklyCommits as NSObject

            save()
        } catch {
            print("Error saving stats: \(error.localizedDescription)")
        }
    }

    func fetchStats() -> UserStats {
        let context = container.viewContext
        let fetchRequest: NSFetchRequest<StatsEntity> = StatsEntity.fetchRequest()
        fetchRequest.fetchLimit = 1

        do {
            if let entity = try context.fetch(fetchRequest).first {
                return UserStats(
                    totalCommits: Int(entity.totalCommits),
                    totalXP: Int(entity.totalXP),
                    coins: Int(entity.coins),
                    lastCommitDate: entity.lastCommitDate,
                    weeklyCommits: entity.weeklyCommits as? [Int] ?? Array(repeating: 0, count: 7)
                )
            }
        } catch {
            print("Error fetching stats: \(error.localizedDescription)")
        }

        return UserStats.empty
    }

    func clearAllData() {
        let entities = ["UserEntity", "GolemEntity", "ActivityEntity", "StatsEntity"]

        for entityName in entities {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)

            do {
                try container.viewContext.execute(deleteRequest)
            } catch {
                print("Error deleting \(entityName): \(error.localizedDescription)")
            }
        }

        save()
    }
}
