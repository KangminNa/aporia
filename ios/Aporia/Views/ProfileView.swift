import AporiaKit
import SwiftUI

/// 6. 내 수준. 항목별 4단계 숙련도.
struct ProfileView: View {
    @Environment(AppModel.self) private var model

    var body: some View {
        List(model.items) { item in
            VStack(alignment: .leading) {
                Text(item.title)
                HStack(spacing: 4) {
                    ForEach(Mastery.allCases, id: \.self) { m in
                        Capsule()
                            .fill(m <= item.masteryLevel ? Color.aporiaAccent : Color.secondary.opacity(0.2))
                            .frame(height: 6)
                    }
                }
                Text(item.masteryLevel.label).font(.caption).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("내 수준")
    }
}
