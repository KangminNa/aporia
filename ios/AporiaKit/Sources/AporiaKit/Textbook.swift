import Foundation

/// "내 교재": 목차 트리에 자료와 보충 설명을 붙인 읽기용 구조.
public struct TextbookSection: Identifiable, Sendable {
    public var id: UUID { item.id }
    public var item: OutlineItem
    public var resources: [Resource]
    public var explainers: [Explainer]
    public var children: [TextbookSection]
}

public enum Textbook {
    /// 평평한 목차 목록을 parent_id와 position으로 트리로 만든다.
    public static func build(items: [OutlineItem], resources: [Resource], explainers: [Explainer]) -> [TextbookSection] {
        let byParent = Dictionary(grouping: items, by: \.parentId)
        let resByItem = Dictionary(grouping: resources.filter { $0.status == .filed }, by: \.outlineItemId)
        let expByItem = Dictionary(grouping: explainers, by: \.outlineItemId)

        func sections(under parent: UUID?) -> [TextbookSection] {
            (byParent[parent] ?? [])
                .sorted { $0.position < $1.position }
                .map { item in
                    TextbookSection(
                        item: item,
                        resources: resByItem[item.id] ?? [],
                        explainers: expByItem[item.id] ?? [],
                        children: sections(under: item.id)
                    )
                }
        }
        return sections(under: nil)
    }

    /// 가장 약한 항목부터. 홈의 "오늘 공부할 곳" 추천에 쓴다.
    public static func weakest(_ items: [OutlineItem], limit: Int = 3) -> [OutlineItem] {
        Array(items.filter { $0.status != .done }
            .sorted { ($0.masteryLevel, $0.position) < ($1.masteryLevel, $1.position) }
            .prefix(limit))
    }
}
