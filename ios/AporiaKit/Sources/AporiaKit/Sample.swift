import Foundation

/// 미리보기와 Supabase 연결 전 개발용 데이터.
public enum Sample {
    public static let topic = Topic(title: "선형대수", goal: "고유값까지 혼자 풀 수 있게")
    public static let items: [OutlineItem] = {
        let t = topic.id
        let a = OutlineItem(topicId: t, title: "벡터와 행렬", position: 0, status: .done, masteryLevel: .canSolve)
        let b = OutlineItem(topicId: t, title: "선형 변환", position: 1, status: .doing, masteryLevel: .concept)
        let c = OutlineItem(topicId: t, title: "고유값과 고유벡터", position: 2, masteryLevel: .unknown)
        let b1 = OutlineItem(topicId: t, parentId: b.id, title: "행렬은 공간을 어떻게 바꾸나", position: 0, status: .doing, masteryLevel: .concept)
        return [a, b, c, b1]
    }()
    public static let inbox: [Resource] = [
        Resource(kind: .video, title: "선형 변환의 직관", url: URL(string: "https://example.com/video"), videoTimestampSec: 312, note: "회전 행렬 부분", source: "safari_ext"),
        Resource(kind: .web, title: "고유값 정리 노트", url: URL(string: "https://example.com/eigen"), excerpt: "Av = λv", source: "share_sheet"),
        Resource(kind: .image, title: "교재 p.84 스크린샷", source: "screenshot"),
    ]
    public static let page = Page(topicId: topic.id, outlineItemId: items[3].id, title: "선형 변환 연습")
    public static let feedback: [Feedback] = [
        Feedback(pageId: page.id, kind: .question, body: "두 번째 열은 e₂가 어디로 가는지예요. 그림에서 e₂를 따라가 볼까요?", anchor: .init(x: 0.42, y: 0.18)),
        Feedback(pageId: page.id, kind: .praise, body: "회전 각도를 정확히 읽었어요.", anchor: .init(x: 0.5, y: 0.32)),
    ]
}
