import SwiftUI

@main
struct Editor2App: App {
    @Environment(\.scenePhase) private var phase

    init() {
        AppContent.boot()      // aplica el contenido descargado antes de que se lea nada
        DispatchQueue.main.asyncAfter(deadline: .now() + 20) { AppContent.confirm() }
    }

    var body: some Scene {
        WindowGroup { ContentView() }
            .onChange(of: phase) { p in if p == .background { AppContent.confirm() } }
    }
}
