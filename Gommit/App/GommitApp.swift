import SwiftUI

@main
struct GommitApp: App {
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var coreDataManager = CoreDataManager.shared

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authViewModel)
                .environment(\.managedObjectContext, coreDataManager.viewContext)
        }
    }
}
