
import SwiftUI
import SwiftData
import UserNotifications

@main
struct MyUCAppApp: App {
    
    init() {
        UNUserNotificationCenter.current().delegate = ForegroundNotificationPresenter.shared
    }
    
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            DailyRecord.self,
            Medication.self,
            MedicationUnit.self,
            MedicationReminder.self,
            TakingMedicationModel.self,
        ])
        let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)

        do {
            return try ModelContainer(for: schema, configurations: [modelConfiguration])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .task { @MainActor in
                    MedicationUnit.seedDefaultsIfNeeded(in: sharedModelContainer.mainContext)
                    await MedicationNotificationScheduler.reschedule(in: sharedModelContainer.mainContext)
                }
        }
        .modelContainer(sharedModelContainer)
    }
}
