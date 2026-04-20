import UIKit

final class FrameManager {
    static let shared = FrameManager()
    private let fileManager = FileManager.default
    private let groupIdentifier = "group.com.gaoyong.EasyScreenshot"

    private init() {}

    /// 优先使用 App Group；未配置 capability 时与 `SimulatedFrameGenerator` 一致退回到 Documents/frames。
    func frameStorageDirectory() -> URL? {
        if let container = fileManager.containerURL(forSecurityApplicationGroupIdentifier: groupIdentifier) {
            return container.appendingPathComponent("frames", isDirectory: true)
        }
        return fileManager.urls(for: .documentDirectory, in: .userDomainMask).first?
            .appendingPathComponent("frames", isDirectory: true)
    }

    func listFrameFiles() -> [URL] {
        guard let dir = frameStorageDirectory() else { return [] }
        do {
            let files = try fileManager.contentsOfDirectory(at: dir, includingPropertiesForKeys: [.creationDateKey], options: .skipsHiddenFiles)
            return files.sorted(by: { $0.lastPathComponent < $1.lastPathComponent })
        } catch {
            print("FrameManager: failed to list frames: \(error)")
            return []
        }
    }

    func loadImages() -> [UIImage] {
        let files = listFrameFiles()
        var images: [UIImage] = []
        for url in files {
            if let data = try? Data(contentsOf: url), let img = UIImage(data: data) {
                images.append(img)
            }
        }
        return images
    }

    func clearFrames() {
        guard let dir = frameStorageDirectory() else { return }
        do {
            let files = try fileManager.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil)
            for f in files { try? fileManager.removeItem(at: f) }
        } catch {
            print("FrameManager: failed to clear frames: \(error)")
        }
    }

    func ensureFramesDirectoryExists() {
        guard let dir = frameStorageDirectory() else { return }
        try? fileManager.createDirectory(at: dir, withIntermediateDirectories: true)
    }
}
