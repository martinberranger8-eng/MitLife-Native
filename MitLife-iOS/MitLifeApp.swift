import SwiftUI

struct MitLifeApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(LifeSimulator())
        }
    }
}
