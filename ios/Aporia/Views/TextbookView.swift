import AporiaKit
import SwiftUI

/// 10. 내 교재. 목차 아래에 붙인 자료와 AI 보충 설명이 쌓인다.
struct TextbookView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List {
            OutlineGroup(model.textbook, children: \.childrenOrNil) { s in
                VStack(alignment: .leading, spacing: 4) {
                    Text(s.item.title).font(.headline)
                    ForEach(s.resources) { r in Label(r.title, systemImage: "paperclip").font(.callout) }
                    ForEach(s.explainers) { e in
                        Label("보충: \(e.title)", systemImage: "lightbulb").font(.callout).foregroundStyle(Color.aporiaWarn)
                    }
                }
            }
        }
        .navigationTitle("내 교재")
    }
}
