# AICompanionLive2DDemo

一个 iOS Live2D 技术 Demo 骨架，用于验证“2D 虚拟主播 + 聊天 + TTS + 表情/动作/换装控制”的产品链路。

当前版本不内置 Live2D Cubism SDK，也不包含商用模型资源。工程先提供可运行的 SwiftUI 占位角色和清晰的 SDK 接入点。

## 功能

- SwiftUI 单页互动界面
- 虚拟主播舞台占位渲染
- 表情切换：开心、生气、害羞、疑惑
- 动作触发：待机、打招呼、跳舞、换衣
- 聊天输入和本地 mock 回复
- 中文系统 TTS
- 语音播放期间驱动嘴型参数
- `Live2DAdapter` 协议，方便替换为 Cubism SDK 实现

## 运行

1. 用完整 Xcode 打开 `AICompanionLive2DDemo.xcodeproj`
2. 选择 iPhone 模拟器
3. 运行 `AICompanionLive2DDemo`

如果 `xcodebuild` 报 Command Line Tools 错误，需要切换完整 Xcode：

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
```

## 后续接入 Live2D

把 Live2D Cubism SDK for Native 加入工程后，用真实 Cubism 渲染视图替换 `Live2DRenderContainer` 或 `Live2DStageView` 中的占位角色。
