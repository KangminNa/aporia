import AporiaKit
import SwiftUI

/// 5. 수집함. 공유 시트·확장·스크린샷으로 들어온 자료를 목차에 붙인다.
struct InboxView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List(model.inbox) { r in
            VStack(alignment: .leading, spacing: 6) {
                HStack {
                    Image(systemName: symbol(r.kind))
                    Text(r.title).font(.headline)
                    Spacer()
                    Text(sourceLabel(r.source)).font(.caption).foregroundStyle(.secondary)
                }
                if let t = r.videoTimestampSec {
                    Text("\(t / 60):\(String(format: "%02d", t % 60)) 부터").font(.caption).foregroundStyle(.secondary)
                }
                if let n = r.note ?? r.excerpt { Text(n).font(.callout).foregroundStyle(.secondary) }
                HStack {
                    Menu("목차에 붙이기") {
                        ForEach(model.items) { item in
                            Button(item.title) { model.file(r, to: item) }
                        }
                    }
                    Button("나중에") { model.postpone(r) }
                }
                .buttonStyle(.bordered)
            }
            .padding(.vertical, 4)
        }
        .overlay { if model.inbox.isEmpty { ContentUnavailableView("수집함이 비었어요", systemImage: "tray") } }
        .navigationTitle("수집함")
    }

    private func symbol(_ k: ResourceKind) -> String {
        switch k { case .web: "globe"; case .video: "play.rectangle"; case .pdf: "doc"; case .image: "photo"; case .note: "note.text" }
    }

    private func sourceLabel(_ s: String) -> String {
        switch s { case "safari_ext": "Safari 확장"; case "chrome_ext": "Chrome 확장"; case "screenshot": "스크린샷"; case "ai": "AI 제안"; default: "공유" }
    }
}
