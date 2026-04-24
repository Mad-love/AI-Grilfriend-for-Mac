# Live2D 接入说明

这个 Demo 先把产品层和控制层搭好，真实 Live2D 接入时重点替换渲染层。

## 资源准备

需要准备：

- Live2D Cubism SDK for Native
- 一个可商用模型目录
- `.model3.json`
- `.moc3`
- 贴图目录
- `.motion3.json`
- `.exp3.json`
- 可选物理文件 `.physics3.json`

建议把测试模型放到：

```text
AICompanionLive2DDemo/Resources/Live2DModels/Mika/
```

## 推荐第一版换装方式

第一版建议每套服装对应一个模型目录：

```text
Live2DModels/
  Mika_Casual/Mika_Casual.model3.json
  Mika_Idol/Mika_Idol.model3.json
  Mika_Night/Mika_Night.model3.json
```

用户点“换衣”时重新加载模型。这样资源管理最简单，适合 MVP。

## App 到 Live2D 的控制映射

当前 Demo 的状态都集中在 `Live2DStageState`：

```swift
struct Live2DStageState {
    var emotion: CompanionEmotion
    var motion: CompanionMotion
    var outfit: Outfit
    var mouthOpen: Double
    var motionNonce: Int
}
```

接入 Cubism 后建议这样映射：

- `emotion` -> `.exp3.json`
- `motion` -> `.motion3.json`
- `outfit` -> 切换模型目录或切换服装参数
- `mouthOpen` -> `ParamMouthOpenY`
- 待机呼吸 -> `ParamBreath`
- 眨眼 -> `ParamEyeLOpen`、`ParamEyeROpen`

## AI 回复格式

正式接入大模型时，推荐后端返回结构化 JSON：

```json
{
  "reply": "当然可以呀，我给你跳一小段。",
  "emotion": "happy",
  "motion": "dance",
  "affinity_delta": 1
}
```

iOS 端收到后：

- 显示 `reply`
- 用 TTS 朗读 `reply`
- 播放 `motion`
- 切换 `emotion`
- 更新亲密度

## MVP 开发顺序

1. 用占位 Demo 跑通 UI 和聊天
2. 加入 Cubism SDK
3. 渲染一个真实模型
4. 接入表情文件
5. 接入动作文件
6. 用 TTS 音量或播放状态驱动 `ParamMouthOpenY`
7. 接入真实大模型接口
8. 增加换装资源和商店
