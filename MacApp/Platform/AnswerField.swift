import AppKit
import SwiftUI

/// A text field that takes keyboard focus when shown and keeps it.
/// An iOS target would supply its own `AnswerField` with the same initializer.
struct AnswerField: NSViewRepresentable {
    /// Called on every keystroke. Return `true` to clear the field.
    let onChange: (String) -> Bool
    let onCancel: () -> Void

    func makeCoordinator() -> Coordinator {
        Coordinator(self)
    }

    func makeNSView(context: Context) -> StickyTextField {
        let field = StickyTextField()
        field.delegate = context.coordinator
        field.font = .monospacedDigitSystemFont(ofSize: 32, weight: .medium)
        field.alignment = .center
        field.bezelStyle = .roundedBezel
        field.isAutomaticTextCompletionEnabled = false
        field.setAccessibilityLabel("Answer")
        return field
    }

    func updateNSView(_ field: StickyTextField, context: Context) {
        context.coordinator.parent = self
        field.takeFocus()
    }

    final class Coordinator: NSObject, NSTextFieldDelegate {
        var parent: AnswerField

        init(_ parent: AnswerField) {
            self.parent = parent
        }

        func controlTextDidChange(_ notification: Notification) {
            guard let field = notification.object as? NSTextField else { return }
            // Clear right away, not on the next SwiftUI update, so a fast next keystroke
            // never lands on the previous answer.
            if parent.onChange(field.stringValue) {
                field.stringValue = ""
            }
        }

        func controlTextDidEndEditing(_ notification: Notification) {
            (notification.object as? StickyTextField)?.takeFocus()
        }

        func control(_ control: NSControl, textView: NSTextView, doCommandBy selector: Selector) -> Bool {
            switch selector {
            case #selector(NSResponder.cancelOperation(_:)):
                parent.onCancel()
                return true
            case #selector(NSResponder.insertNewline(_:)),
                 #selector(NSResponder.insertTab(_:)),
                 #selector(NSResponder.insertBacktab(_:)):
                // These would end editing or select the text.
                return true
            default:
                return false
            }
        }
    }
}

final class StickyTextField: NSTextField {
    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        takeFocus()
    }

    func takeFocus() {
        // Deferred: AppKit ignores focus changes made while it is still moving focus.
        DispatchQueue.main.async { [weak self] in
            guard let self, let window, currentEditor() == nil else { return }
            window.makeFirstResponder(self)
        }
    }
}
