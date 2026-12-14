import AporiaKit
import SwiftUI

/// 4. AI 연결. 구독은 확인하지 않는다: AI 앱에서 도구 호출이 들어오면 ai_connections가 생기고 '연결됨'이 된다.
struct ConnectView: View {
    @Environment(AppModel.self) private var model
    private let mcpURL = "https://mcp.[앱 도메인]/mcp"

    var body: some View {
        Form {
            Section("1. 연결 주소 복사") {
                HStack {
                    Text(mcpURL).font(.system(.callout, design: .monospaced))
                    Spacer()
                    Button("복사") { UIPasteboard.general.string = mcpURL }
                }
            }
            Section("2. 웹에서 Claude에 커넥터 추가 (처음 한 번)") {
                Text("iPad의 Claude 앱에서는 아직 새 커넥터를 추가할 수 없어요. Safari나 컴퓨터에서 claude.ai의 커넥터 설정에 붙여넣으세요.")
                Link("Safari에서 claude.ai 열기", destination: URL(string: "https://claude.ai")!)
            }
            Section("3. Aporia 계정으로 로그인해 연결 허용") {
                Text("연결되면 이후엔 iPad의 Claude 앱에서도 그대로 써요. “공부 맵 보여줘”라고 해서 확인해 보세요.")
            }
            Section {
                if model.connection != nil {
                    Label("연결됨", systemImage: "checkmark.circle.fill").foregroundStyle(Color.aporiaAccent)
                } else {
                    Label("연결을 기다리는 중…", systemImage: "clock").foregroundStyle(Color.aporiaWarn)
                }
            }
            Section {
                Text("ChatGPT는 앱 디렉터리 심사 후 지원해요.").foregroundStyle(.secondary)
            }
        }
        .navigationTitle("AI 연결")
    }
}
