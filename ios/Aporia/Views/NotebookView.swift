import AporiaKit
import PencilKit
import SwiftUI

/// 2. 필기 + AI 피드백. 피드백은 페이지 상대 좌표(0~1)에 핀으로 뜬다.
/// TODO: 저장 시 스냅샷 PNG를 page-snapshots/{user_id}/{page_id}.png로 올리고,
///       Vision으로 필기를 인식해 pages.ocr_text를 갱신한다(AI가 get_current_page로 읽음).
struct NotebookView: View {
    @Environment(AppModel.self) private var model
    @State private var drawing = PKDrawing()
    @State private var selected: Feedback?

    var body: some View {
        GeometryReader { geo in
            ZStack(alignment: .topLeading) {
                CanvasView(drawing: $drawing)
                ForEach(model.feedback) { f in
                    if let a = f.anchor {
                        Button { selected = f } label: {
                            Image(systemName: f.kind == .praise ? "hand.thumbsup.circle.fill" : "questionmark.circle.fill")
                                .font(.title2)
                                .foregroundStyle(f.kind == .praise ? Color.aporiaAccent : Color.aporiaWarn)
                        }
                        .position(x: a.x * geo.size.width, y: a.y * geo.size.height)
                    }
                }
            }
        }
        .background(Color.white)
        .navigationTitle(model.currentPage.title ?? "필기")
        .popover(item: $selected) { f in
            Text(f.body).padding().frame(maxWidth: 320)
        }
    }
}

struct CanvasView: UIViewRepresentable {
    @Binding var drawing: PKDrawing

    func makeUIView(context: Context) -> PKCanvasView {
        let v = PKCanvasView()
        v.drawingPolicy = .pencilOnly
        v.backgroundColor = .clear
        v.delegate = context.coordinator
        v.drawing = drawing
        let picker = PKToolPicker()
        picker.setVisible(true, forFirstResponder: v)
        picker.addObserver(v)
        context.coordinator.picker = picker
        DispatchQueue.main.async { v.becomeFirstResponder() }
        return v
    }

    func updateUIView(_ v: PKCanvasView, context: Context) {
        if v.drawing != drawing { v.drawing = drawing }
    }

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    final class Coordinator: NSObject, PKCanvasViewDelegate {
        let parent: CanvasView
        var picker: PKToolPicker?
        init(_ parent: CanvasView) { self.parent = parent }
        func canvasViewDrawingDidChange(_ v: PKCanvasView) { parent.drawing = v.drawing }
    }
}
