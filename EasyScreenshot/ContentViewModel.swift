import Foundation
import Combine

final class ContentViewModel: ObservableObject {
    // 占位扩展 bundle id，请在生成 Xcode target 时替换为实际 value
    @Published var extensionBundleID: String = "com.gaoyong.EasyScreenshot.BroadcastUpload"
}
