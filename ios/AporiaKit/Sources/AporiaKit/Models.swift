import Foundation

// Supabase 테이블과 1:1. 열 이름은 snake_case로 디코딩한다(JSONDecoder.aporia).

public struct Topic: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var title: String
    public var goal: String?
    public var deadline: String?
    public init(id: UUID = UUID(), title: String, goal: String? = nil, deadline: String? = nil) {
        self.id = id; self.title = title; self.goal = goal; self.deadline = deadline
    }
}

public enum ItemStatus: String, Codable, Sendable { case todo, doing, done }

public enum Mastery: Int, Codable, CaseIterable, Sendable, Comparable {
    case unknown = 0, concept, canSolve, canApply
    public var label: String {
        switch self {
        case .unknown: "모름"
        case .concept: "개념 이해"
        case .canSolve: "풀 수 있음"
        case .canApply: "응용 가능"
        }
    }
    public static func < (a: Mastery, b: Mastery) -> Bool { a.rawValue < b.rawValue }
}

public struct OutlineItem: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var topicId: UUID
    public var parentId: UUID?
    public var title: String
    public var position: Int
    public var status: ItemStatus
    public var masteryLevel: Mastery
    public init(id: UUID = UUID(), topicId: UUID, parentId: UUID? = nil, title: String,
                position: Int = 0, status: ItemStatus = .todo, masteryLevel: Mastery = .unknown) {
        self.id = id; self.topicId = topicId; self.parentId = parentId; self.title = title
        self.position = position; self.status = status; self.masteryLevel = masteryLevel
    }
}

public enum ResourceKind: String, Codable, Sendable { case web, video, pdf, image, note }
public enum ResourceStatus: String, Codable, Sendable { case inbox, filed, later, archived }
public enum ContentLevel: String, Codable, Sendable { case intro, core, advanced }

public struct Resource: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var outlineItemId: UUID?
    public var kind: ResourceKind
    public var title: String
    public var url: URL?
    public var excerpt: String?
    public var videoTimestampSec: Int?
    public var note: String?
    public var level: ContentLevel?
    public var status: ResourceStatus
    public var source: String
    public init(id: UUID = UUID(), outlineItemId: UUID? = nil, kind: ResourceKind, title: String,
                url: URL? = nil, excerpt: String? = nil, videoTimestampSec: Int? = nil, note: String? = nil,
                level: ContentLevel? = nil, status: ResourceStatus = .inbox, source: String = "share_sheet") {
        self.id = id; self.outlineItemId = outlineItemId; self.kind = kind; self.title = title; self.url = url
        self.excerpt = excerpt; self.videoTimestampSec = videoTimestampSec; self.note = note
        self.level = level; self.status = status; self.source = source
    }
}

public struct Page: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var topicId: UUID?
    public var outlineItemId: UUID?
    public var title: String?
    public var ocrText: String?
    public var snapshotPath: String?
    public init(id: UUID = UUID(), topicId: UUID? = nil, outlineItemId: UUID? = nil, title: String? = nil) {
        self.id = id; self.topicId = topicId; self.outlineItemId = outlineItemId; self.title = title
    }
}

public enum FeedbackKind: String, Codable, Sendable { case hint, question, praise, mistake }

public struct Feedback: Codable, Identifiable, Hashable, Sendable {
    public struct Anchor: Codable, Hashable, Sendable { public var x: Double; public var y: Double }
    public var id: UUID
    public var pageId: UUID
    public var kind: FeedbackKind
    public var body: String
    public var anchor: Anchor?
    public init(id: UUID = UUID(), pageId: UUID, kind: FeedbackKind, body: String, anchor: Anchor? = nil) {
        self.id = id; self.pageId = pageId; self.kind = kind; self.body = body; self.anchor = anchor
    }
}

public struct Explainer: Codable, Identifiable, Hashable, Sendable {
    public var id: UUID
    public var outlineItemId: UUID
    public var title: String
    public var bodyMd: String
    public var level: ContentLevel
    public var sourceResourceIds: [UUID]
    public init(id: UUID = UUID(), outlineItemId: UUID, title: String, bodyMd: String,
                level: ContentLevel, sourceResourceIds: [UUID]) {
        self.id = id; self.outlineItemId = outlineItemId; self.title = title; self.bodyMd = bodyMd
        self.level = level; self.sourceResourceIds = sourceResourceIds
    }
}

public struct AIConnection: Codable, Hashable, Sendable {
    public var firstCallAt: Date
    public var lastCallAt: Date
}

public extension JSONDecoder {
    static var aporia: JSONDecoder {
        let d = JSONDecoder()
        d.keyDecodingStrategy = .convertFromSnakeCase
        d.dateDecodingStrategy = .iso8601
        return d
    }
}
