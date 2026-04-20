import AVFoundation
import CoreImage
import ReplayKit
import UIKit

/// 将屏幕广播中的视频帧按时间间隔写入 App Group，供主 App 合成长图。
final class SampleHandler: RPBroadcastSampleHandler {

    private let groupIdentifier = "group.com.gaoyong.EasyScreenshot"
    private let ciContext = CIContext(options: nil)

    private var frameIndex = 0
    private var lastWriteTime: CFTimeInterval = 0
    /// 限制写入频率，避免磁盘与内存压力（长截图通常不需要每帧都存）。
    private let minWriteInterval: CFTimeInterval = 0.5

    private var framesDirectoryURL: URL? {
        FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: groupIdentifier)?
            .appendingPathComponent("frames", isDirectory: true)
    }

    override func broadcastStarted(withSetupInfo setupInfo: [String: NSObject]?) {
        frameIndex = 0
        lastWriteTime = 0
        guard let dir = framesDirectoryURL else {
            finishBroadcastWithError(NSError(
                domain: "EasyScreenshot",
                code: -1,
                userInfo: [NSLocalizedDescriptionKey: "无法访问 App Group 容器，请检查扩展与主 App 的 App Groups 与签名。"]
            ))
            return
        }
        do {
            try FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let files = try FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)
            for f in files {
                try? FileManager.default.removeItem(at: f)
            }
        } catch {
            finishBroadcastWithError(error)
        }
    }

    override func processSampleBuffer(_ sampleBuffer: CMSampleBuffer, with sampleBufferType: RPSampleBufferType) {
        guard sampleBufferType == .video else { return }

        let now = CACurrentMediaTime()
        guard now - lastWriteTime >= minWriteInterval else { return }
        lastWriteTime = now

        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else { return }

        let uiImage = UIImage(cgImage: cgImage, scale: 1.0, orientation: .up)
        guard let data = uiImage.jpegData(compressionQuality: 0.65) else { return }

        guard let dir = framesDirectoryURL else { return }
        frameIndex += 1
        let name = "frame_\(Int(Date().timeIntervalSince1970 * 1000))_\(frameIndex).jpg"
        let url = dir.appendingPathComponent(name)
        do {
            try data.write(to: url)
        } catch {
            // 单次写入失败不终止广播；连续失败可考虑 finishBroadcastWithError
            NSLog("EasyScreenshot broadcast: write failed: \(error.localizedDescription)")
        }
    }
}
