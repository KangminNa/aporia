import SwiftUI

enum Screen: String, CaseIterable, Identifiable {
    case home = "홈", textbook = "내 교재", notebook = "필기", inbox = "수집함", profile = "내 수준", connect = "AI 연결"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .home: "map"
        case .textbook: "book.closed"
        case .notebook: "pencil.and.scribble"
        case .inbox: "tray"
        case .profile: "chart.bar"
        case .connect: "link"
        }
    }
}

struct RootView: View {
    @Environment(AppModel.self) private var model
    @State private var screen: Screen? = .home

    var body: some View {
        NavigationSplitView {
            List(Screen.allCases, selection: $screen) { s in
                Label(s.rawValue, systemImage: s.symbol)
                    .badge(s == .inbox ? model.inbox.count : 0)
            }
            .navigationTitle("Aporia")
        } detail: {
            switch screen ?? .home {
            case .home: HomeView()
            case .textbook: TextbookView()
            case .notebook: NotebookView()
            case .inbox: InboxView()
            case .profile: ProfileView()
            case .connect: ConnectView()
            }
        }
    }
}
