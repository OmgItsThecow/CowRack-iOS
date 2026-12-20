import SwiftUI

@main
struct CowRackApp: App {
    @StateObject private var viewModel = RackViewModel()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(viewModel)
                .preferredColorScheme(.dark)
        }
    }
}
