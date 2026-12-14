import Foundation
import Testing
@testable import AporiaKit

@Test func buildsTreeInPositionOrder() {
    let t = UUID()
    let root2 = OutlineItem(topicId: t, title: "B", position: 1)
    let root1 = OutlineItem(topicId: t, title: "A", position: 0)
    let child = OutlineItem(topicId: t, parentId: root2.id, title: "B-1")
    let filed = Resource(outlineItemId: child.id, kind: .web, title: "r", status: .filed)
    let inbox = Resource(outlineItemId: child.id, kind: .web, title: "x", status: .inbox)
    let ex = Explainer(outlineItemId: child.id, title: "e", bodyMd: "", level: .intro, sourceResourceIds: [filed.id])

    let tree = Textbook.build(items: [root2, child, root1], resources: [filed, inbox], explainers: [ex])

    #expect(tree.map(\.item.title) == ["A", "B"])
    #expect(tree[1].children.map(\.item.title) == ["B-1"])
    #expect(tree[1].children[0].resources.map(\.title) == ["r"])  // inbox 자료는 교재에 안 들어감
    #expect(tree[1].children[0].explainers.count == 1)
}

@Test func weakestSkipsDoneAndSortsByMastery() {
    let names = Textbook.weakest(Sample.items).map(\.title)
    #expect(names.first == "고유값과 고유벡터")
    #expect(!names.contains("벡터와 행렬"))
}

@Test func decodesSnakeCaseRows() throws {
    let json = #"{"id":"6F9619FF-8B86-D011-B42D-00C04FC964FF","page_id":"6F9619FF-8B86-D011-B42D-00C04FC964FE","kind":"hint","body":"b","anchor":{"x":0.1,"y":0.2}}"#
    let f = try JSONDecoder.aporia.decode(Feedback.self, from: Data(json.utf8))
    #expect(f.kind == .hint)
    #expect(f.anchor?.y == 0.2)
}
