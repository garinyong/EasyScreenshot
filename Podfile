# 用法: 在仓库根目录执行 `pod install`，之后始终用 EasyScreenshot.xcworkspace 打开工程（勿再单独打开 .xcodeproj）。
platform :ios, '17.0'

install! 'cocoapods', :warn_for_unused_master_specs_repo => false

project 'EasyScreenshot.xcodeproj'

target 'EasyScreenshot' do
  use_frameworks!

  # 在此添加 CocoaPods 依赖，例如:
  # pod 'SnapKit', '~> 5.7'
end

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '17.0'
    end
  end
end
