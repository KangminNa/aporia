import AporiaKit
import SwiftUI

/// 9. 목차 같이 만들기. AI 제안(outline_proposals)은 여기서 수락해야 확정된다.
struct OutlineView: View {
    @Environment(AppModel.self) private var model
    let topic: Topic

    var body: some View {
        List {
            Section {
                Text("AI가 제안한 목차는 이 화면에 ‘제안됨’으로 나타나요. 고치고 수락하면 내 교재의 뼈대가 돼요.")
                    .font(.callout).foregroundStyle(.secondary)
            }
            OutlineGroup(model.textbook.filter { $0.item.topicId == topic.id }, children: \.childrenOrNil) { section in
                HStack {
                    Image(systemName: section.item.status == .done ? "checkmark.circle.fill" : "circle")
                        .foregroundStyle(section.item.status == .done ? Color.aporiaAccent : .secondary)
                    Text(section.item.title)
                    Spacer()
                    Text(section.item.masteryLevel.label).font(.caption).foregroundStyle(.secondary)
                }
            }
        }
        .navigationTitle(topic.title)
    }
}

extension TextbookSection {
    var childrenOrNil: [TextbookSection]? { children.isEmpty ? nil : children }
}
