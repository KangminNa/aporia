import AporiaKit
import SwiftUI

@main
struct AporiaApp: App {
    @State private var model = AppModel.sample

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(model)
                .tint(.aporiaAccent)
        }
    }
}

extension Color {
    static let aporiaAccent = Color(red: 0x2F / 255, green: 0x5B / 255, blue: 0xEA / 255)
    static let aporiaWarn = Color(red: 0xD9 / 255, green: 0x66 / 255, blue: 0x1F / 255)
    static let aporiaGround = Color(red: 0xF6 / 255, green: 0xF6 / 255, blue: 0xF3 / 255)
}
