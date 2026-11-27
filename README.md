# FF14 Pink ReShade Presets

给《最终幻想14》用的粉色系 ReShade 预设集：三档樱花粉 + 三档人像（自动景深）+ 一键关闭。

预设本身只做调色、柔光、暗角与景深，不修改游戏文件，也不包含任何第三方着色器代码。

## 包含的预设

| 文件 | 风格 | 说明 |
|---|---|---|
| `Pink_Sakura_Soft` | 淡樱 | 粉感很轻、提亮暗部、无暗角，日常推剧情用 |
| `Pink_Sakura` | 樱花 | 粉调明显、奶油暗部、轻微暗角 + 柔光 |
| `Pink_Sakura_Day` | 日常 | 比 Sakura 更克制，暗部不压紫 |
| `Pink_Rose` | 玫瑰 | 粉紫更重、对比更高、暗角明显，夜景/拍照 |
| `Pink_Portrait` | 人像 | 自动对焦景深 + 粉调，背景自动虚化 |
| `Pink_Portrait_UI` | 人像 + UI 保护 | 同上，但 UI 保持清晰（靠 KeepUIX） |
| `Pink_Portrait_Detail` | 人像 + 暗部细节 | 提亮暗部 + Clarity 局部对比 |
| `00_Off` | 关闭 | 一键关掉所有效果 |

## 依赖

- **ReShade 6.x**（with full add-on support，FF14 必须用这个版本）
- **qUINT**：`qUINT_lightroom.fx`、`qUINT_bloom.fx`、`qUINT_sharp.fx`、`qUINT_dof.fx`、`qUINT_common.fxh`
- **KeepUIX**（仅 `Pink_Portrait_UI` 需要）
- **Clarity / AstrayFX**（仅 `Pink_Portrait_Detail` 需要）

## ⚠️ 必须打的一个补丁

qUINT 的 `qUINT_lightroom.fx` 上游有一处 bug：Tint 的分支判断用了温度的符号，导致**温度为正时，正值 Tint 会把画面推向绿色**（色相 0.311 ≈ 112°）。请把这一行：

```hlsl
color.rgb = LIGHTROOM_GLOBAL_TEMPERATURE > 0 ? lerp(color.rgb, hsl_to_rgb(float3(0.31111, 1.0, hsl_color.z)), LIGHTROOM_GLOBAL_TINT) : lerp(color.rgb, hsl_to_rgb(float3(0.81111, 1.0, hsl_color.z)), -LIGHTROOM_GLOBAL_TINT);
```

改成：

```hlsl
color.rgb = LIGHTROOM_GLOBAL_TINT > 0 ? lerp(color.rgb, hsl_to_rgb(float3(0.93000, 1.0, hsl_color.z)), LIGHTROOM_GLOBAL_TINT) : lerp(color.rgb, hsl_to_rgb(float3(0.31111, 1.0, hsl_color.z)), -LIGHTROOM_GLOBAL_TINT);
```

两处改动：
1. 判断条件 `LIGHTROOM_GLOBAL_TEMPERATURE` → `LIGHTROOM_GLOBAL_TINT`（修 bug）
2. 正值目标色相 `0.81111`（292°，偏紫）→ `0.93000`（335°，玫瑰粉）

不打补丁的话，粉色会变成绿色或紫罗兰色。

## 安装

```powershell
# 默认安装到 D:\FF14\FFXIV\game
powershell -ExecutionPolicy Bypass -File .\install.ps1

# 指定游戏目录
powershell -ExecutionPolicy Bypass -File .\install.ps1 -GamePath "C:\Program Files (x86)\SquareEnix\FINAL FANTASY XIV - A Realm Reborn\game"

# 顺便自动下载并修补 qUINT_lightroom.fx
powershell -ExecutionPolicy Bypass -File .\install.ps1 -PatchLightroom
```

手动安装：把 `presets/*.ini` 复制到 `<游戏目录>\reshade-presets\`。

装完在游戏内按 `Home` 打开 ReShade，预设下拉框里选即可。

## 使用建议

- 游戏内画面设置：FXAA 开、临边昏暗关、辉光开
- 人像预设自带自动对焦景深：`ADOF` 的对焦中心默认在画面 (0.45, 0.50)，人物不在中间时调 `Autofocus Center`
- 截图前按 `Scroll Lock` 隐藏 HUD；`Pink_Portrait_UI` 可以不隐藏
- 背景虚化强度：`ADOF` → `Bokeh Maximal Blur Size`（默认 14，越大越糊）

## 常用微调

| 想要 | 调 Lightroom |
|---|---|
| 更粉 / 更淡 | Global White Balance: Tint |
| 粉得更艳 | Palette → Magenta Saturation |
| 暗部更亮 | Curves → Shadows / Blacks Curve |
| 去掉暗角 | Vignette → 关 Enable Vignette Effect |
| 去绿 | Palette → Green Saturation 往负 |

## 已知限制

- UI 保护（`Pink_Portrait_UI`）依赖“UI 深度为 0”，在部分 7.x 场景可能失效，出现 UI 变黑/闪烁时请改用 `Pink_Portrait` 并隐藏 HUD。
- 预设只包含参数，不含第三方着色器；缺少依赖时 ReShade 会显示红色条目，按“依赖”一节补齐即可。

## License

预设与脚本以 MIT 协议发布，见 [LICENSE](LICENSE)。第三方组件见 [NOTICE.md](NOTICE.md)。
