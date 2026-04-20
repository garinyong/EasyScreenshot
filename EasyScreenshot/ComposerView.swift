import SwiftUI
import UIKit

struct ComposerView: View {
    @State private var composedImage: UIImage?
    @State private var isSimulating = false
    @State private var saveMessage: String?
    @State private var photoSaver = PhotoSaveDelegate()

    var body: some View {
        VStack {
            ScrollView {
                if let img = composedImage {
                    Image(uiImage: img)
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: .infinity)
                } else {
                    Text("暂无合成图")
                        .foregroundStyle(.secondary)
                        .frame(maxWidth: .infinity, minHeight: 120)
                }
            }
            .frame(maxHeight: .infinity)

            if let saveMessage {
                Text(saveMessage)
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }

            HStack {
                Button(isSimulating ? "停止模拟" : "开始模拟") {
                    toggleSimulation()
                }
                .buttonStyle(.bordered)

                Button("合成长图") {
                    compose()
                }
                .buttonStyle(.borderedProminent)

                Button("清除帧") {
                    FrameManager.shared.clearFrames()
                    composedImage = nil
                }
                .buttonStyle(.bordered)
            }
            .padding()
        }
        .navigationTitle("合成器")
        .onDisappear {
            SimulatedFrameGenerator.shared.stopGenerating()
            isSimulating = false
        }
    }

    private func toggleSimulation() {
        if isSimulating {
            SimulatedFrameGenerator.shared.stopGenerating()
            isSimulating = false
        } else {
            FrameManager.shared.ensureFramesDirectoryExists()
            SimulatedFrameGenerator.shared.startGenerating()
            isSimulating = true
        }
    }

    private func compose() {
        let imgs = FrameManager.shared.loadImages()
        composedImage = UIImage.verticallyConcatenate(images: imgs)
        guard let img = composedImage else {
            saveMessage = "没有可合成的帧，请先开始模拟或从扩展写入帧。"
            return
        }
        saveMessage = nil
        photoSaver.save(img) { error in
            saveMessage = error.map { "保存到相册失败：\($0.localizedDescription)" } ?? "已保存到相册。"
        }
    }
}

/// 包装 `UIImageWriteToSavedPhotosAlbum` 以在主线程拿到保存结果。
private final class PhotoSaveDelegate: NSObject {
    private var completion: ((Error?) -> Void)?

    func save(_ image: UIImage, completion: @escaping (Error?) -> Void) {
        self.completion = completion
        UIImageWriteToSavedPhotosAlbum(image, self, #selector(image(_:didFinishSavingWithError:contextInfo:)), nil)
    }

    /// 方法名与签名必须与 `UIImageWriteToSavedPhotosAlbum` 要求一致。
    @objc private func image(_ image: UIImage, didFinishSavingWithError error: Error?, contextInfo: UnsafeRawPointer?) {
        let callback = completion
        completion = nil
        DispatchQueue.main.async {
            callback?(error)
        }
    }
}
