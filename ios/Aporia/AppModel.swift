import AporiaKit
import Foundation
import Observation

/// 앱 상태. 지금은 샘플 데이터로 동작한다.
/// TODO: supabase-swift로 교체 — 로그인(Sign in with Apple), 테이블 조회,
///       feedback·explainers·ai_connections realtime 구독.
@MainActor @Observable
final class AppModel {
    var topics: [Topic]
    var items: [OutlineItem]
    var resources: [Resource]
    var explainers: [Explainer]
    var currentPage: Page
    var feedback: [Feedback]
    var connection: AIConnection?

    init(topics: [Topic], items: [OutlineItem], resources: [Resource], explainers: [Explainer],
         currentPage: Page, feedback: [Feedback], connection: AIConnection?) {
        self.topics = topics; self.items = items; self.resources = resources; self.explainers = explainers
        self.currentPage = currentPage; self.feedback = feedback; self.connection = connection
    }

    static var sample: AppModel {
        AppModel(topics: [Sample.topic], items: Sample.items, resources: Sample.inbox, explainers: [],
                 currentPage: Sample.page, feedback: Sample.feedback, connection: nil)
    }

    var inbox: [Resource] { resources.filter { $0.status == .inbox } }

    func file(_ resource: Resource, to item: OutlineItem) {
        guard let i = resources.firstIndex(where: { $0.id == resource.id }) else { return }
        resources[i].status = .filed
        resources[i].outlineItemId = item.id
    }

    func postpone(_ resource: Resource) {
        guard let i = resources.firstIndex(where: { $0.id == resource.id }) else { return }
        resources[i].status = .later
    }

    var textbook: [TextbookSection] {
        Textbook.build(items: items, resources: resources, explainers: explainers)
    }
}
