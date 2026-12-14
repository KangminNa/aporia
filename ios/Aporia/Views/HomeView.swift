import AporiaKit
import SwiftUI

/// 1. 홈 · 공부 맵
struct HomeView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List {
            Section("오늘 공부할 곳") {
                ForEach(Textbook.weakest(model.items)) { item in
                    HStack {
                        Text(item.title)
                        Spacer()
                        Text(item.masteryLevel.label).foregroundStyle(.secondary)
                    }
                }
            }
            Section {
                Text("Claude 앱에서 “오늘 공부 시작”이라고 말하면, 새 자료 분류와 오늘 할 일을 같이 정해요.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            ForEach(model.topics) { topic in
                Section(topic.title) {
                    NavigationLink("목차 같이 만들기") { OutlineView(topic: topic) }
                    if let goal = topic.goal { Text(goal).foregroundStyle(.secondary) }
                }
            }
        }
        .navigationTitle("공부 맵")
    }
}
