import UIKit

/// 模拟帧生成器：在没有广播时，用于本地生成测试帧（与 `FrameManager` 使用同一存储目录）。
final class SimulatedFrameGenerator {
    static let shared = SimulatedFrameGenerator()

    private let fileManager = FileManager.default
    private var timer: Timer?
    private var counter: Int = 0

    private init() {}

    func startGenerating(every seconds: TimeInterval = 0.5) {
        stopGenerating()
        counter = 0
        let t = Timer(timeInterval: seconds, repeats: true, block: { [weak self] _ in
            self?.generateOne()
        })
        timer = t
        RunLoop.main.add(t, forMode: .common)
    }

    func stopGenerating() {
        timer?.invalidate()
        timer = nil
    }

    private func generateOne() {
        let size = CGSize(width: 1080, height: 1920)
        let rendererFormat = UIGraphicsImageRendererFormat()
        rendererFormat.scale = 1
        let renderer = UIGraphicsImageRenderer(size: size, format: rendererFormat)
        let image = renderer.image { ctx in
            // 背景
            let hue = CGFloat((counter % 12)) / 12.0
            UIColor(hue: hue, saturation: 0.6, brightness: 0.9, alpha: 1).setFill()
            ctx.fill(CGRect(origin: .zero, size: size))

            // 时间标签
            let ts = Int(Date().timeIntervalSince1970 * 1000)
            let text = "Frame \(counter) - \(ts)"
            let attrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.systemFont(ofSize: 48),
                .foregroundColor: UIColor.white
            ]
            let textPoint = CGPoint(x: 20, y: 40)
            (text as NSString).draw(at: textPoint, withAttributes: attrs)

            // 小标记
            let mark = "\(counter)"
            let markAttrs: [NSAttributedString.Key: Any] = [
                .font: UIFont.boldSystemFont(ofSize: 220),
                .foregroundColor: UIColor.white.withAlphaComponent(0.06)
            ]
            let markSize = (mark as NSString).size(withAttributes: markAttrs)
            let markPoint = CGPoint(x: size.width - markSize.width - 40, y: size.height - markSize.height - 60)
            (mark as NSString).draw(at: markPoint, withAttributes: markAttrs)
        }

        // 使用 JPEG，质量 0.9
        guard let data = image.jpegData(compressionQuality: 0.9) else { return }
        counter += 1

        guard let dir = FrameManager.shared.frameStorageDirectory() else {
            print("SimulatedFrameGenerator: no frame storage directory")
            return
        }
        do {
            try fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
            let filename = "frame_\(Int(Date().timeIntervalSince1970 * 1000))_\(counter).jpg"
            let url = dir.appendingPathComponent(filename)
            try data.write(to: url)
            print("SimulatedFrameGenerator: wrote \(url.path)")
        } catch {
            print("SimulatedFrameGenerator: write error: \(error)")
        }
    }
}
