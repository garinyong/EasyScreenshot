import SwiftUI
import ReplayKit
import UIKit

/// `RPSystemBroadcastPickerView` 必须用非零初始尺寸，否则系统录制按钮可能完全不绘制。
struct BroadcastPickerView: UIViewRepresentable {

    var preferredExtensionBundleID: String
    /// 触摸与绘制区域（系统建议至少约 44pt，录制按钮在大尺寸下更清晰）
    var edgeLength: CGFloat = 72

    func makeUIView(context: Context) -> RPSystemBroadcastPickerView {
        let picker = RPSystemBroadcastPickerView(
            frame: CGRect(origin: .zero, size: CGSize(width: edgeLength, height: edgeLength))
        )
        picker.preferredExtension = preferredExtensionBundleID
        picker.showsMicrophoneButton = false
        picker.backgroundColor = .clear
        picker.clipsToBounds = false
        // 录制圆点使用 tint，避免在浅色背景下几乎看不见
        picker.tintColor = .systemRed
        picker.isOpaque = false
        return picker
    }

    func updateUIView(_ uiView: RPSystemBroadcastPickerView, context: Context) {
        uiView.preferredExtension = preferredExtensionBundleID
        let side = edgeLength
        if uiView.bounds.width != side || uiView.bounds.height != side {
            uiView.bounds = CGRect(origin: .zero, size: CGSize(width: side, height: side))
            uiView.layoutIfNeeded()
        }
    }

    @available(iOS 16.0, *)
    func sizeThatFits(_ proposal: ProposedViewSize, uiView: RPSystemBroadcastPickerView, context: Context) -> CGSize? {
        CGSize(width: edgeLength, height: edgeLength)
    }
}
