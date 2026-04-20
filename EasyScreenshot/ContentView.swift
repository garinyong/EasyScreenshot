import SwiftUI

struct ContentView: View {
    @StateObject private var vm = ContentViewModel()

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {
                Text("EasyScreenshot - ReplayKit 长截图原型")
                    .font(.title2)
                    .multilineTextAlignment(.center)
                    .padding(.top, 20)

                VStack(spacing: 10) {
                    Text("屏幕广播")
                        .font(.headline)
                    Text("点击下方红色录制按钮，在列表中选择「EasyScreenshot 广播」")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)

                    ZStack {
                        RoundedRectangle(cornerRadius: 20, style: .continuous)
                            .fill(.quaternary.opacity(0.6))
                            .frame(width: 120, height: 120)

                        BroadcastPickerView(preferredExtensionBundleID: vm.extensionBundleID, edgeLength: 88)
                            .frame(width: 88, height: 88)
                    }
                    .accessibilityLabel("开始屏幕广播")

                    Text("模拟器上录制按钮可能不显示，请使用真机；广播开始后切换到其它 App 滚动界面即可采集帧。")
                        .font(.caption)
                        .foregroundStyle(.tertiary)
                        .multilineTextAlignment(.center)
                }
                .padding(.horizontal)

                Text("采集完成后回到本 App，打开合成页面合成长图。\n也可在本 App 内用「模拟帧」测试合成流程。")
                    .font(.body)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)

                NavigationLink("打开合成页面", destination: ComposerView())
                    .buttonStyle(.borderedProminent)

                Spacer()
            }
            .navigationTitle("首页")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("清理帧") {
                        FrameManager.shared.clearFrames()
                    }
                }
            }
        }
        .environmentObject(vm)
        .onAppear {
            FrameManager.shared.ensureFramesDirectoryExists()
        }
    }
}
