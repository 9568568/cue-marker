# cue-marker 手机打点标记工具

给歌曲打 Cue 点编 DMX 灯光的手机工具：边听歌边在节点打标记，导出时间线到灯光软件填灯光值。

## 功能

- 导入本地歌曲播放（mp3/wav 等，只在本地播放、不上传），底部大按钮打点，精确到 0.01 秒（`mm:ss.cc`），带震动反馈
- 每个标记可写备注、选荧光棒 15 种预设颜色（红色/绿色/蓝色/粉色/白色/橘黄色/淡蓝色/淡绿色/粉紫色/橙色/淡粉色/海蓝色/淡黄色/草绿色/淡红色，另有「无」和「关灯」）、选分区（全部/分区 1–8）；旧版颜色值自动兼容（黄→淡黄色、紫→粉紫色、青→淡蓝色、粉→粉色）
- 标记可微调时间（±0.1s/±1s）、删除、点时间跳转播放；列表显示与上一点的间隔
- 多首歌项目保存（只存歌名和标记数据）；播放支持拖动、±10 秒、0.5×–2× 变速
- 深色主题，适合演出环境；离线可用

## 导出格式

| 格式 | 用途 |
|---|---|
| TXT / CSV 清单 | 序号、时间、秒数、颜色、分区、备注；可复制到剪贴板 |
| QLC+ `.qxw` | QLC+ 4.x 工程：每标记一步（Sequence 或 Chaser 可选），Hold = 标记间隔，含 Show 时间轴 |
| 小蝴蝶 FQ512 `.shw` | 每标记一个场景，停留 = 标记间隔，颜色按分区通道映射直接写入 DMX 通道值 |

`.shw` / `.qxw` 格式要点见 [docs/fq512-shw-format.md](docs/fq512-shw-format.md)。
示例文件在 [examples/](examples/)，可先在电脑灯光软件里打开验证。

### 分区通道映射（默认）

项目设置里可改每个分区的起始 DMX 通道和通道顺序（RGB/RBG/GRB/GBR/BRG/BGR）：

- 分区 1–4 默认启用，起始通道 1 / 4 / 7 / 10，RGB 顺序
- 分区 5–8 默认禁用，起始通道 13 / 16 / 19 / 22
- 标记选「全部」时颜色写进所有已启用分区；未设颜色的场景通道全零
- 首标记前自动加黑场场景保持与歌曲同步；`.shw` 无场景名字段，备注对照清单看

## 用法

1. 新建项目（填歌名）→ 导入歌曲
2. 播放中听到节点按底部「打点」按钮
3. 给标记补备注、颜色、分区（可事后改）
4. 导出 `.shw` / `.qxw` / 清单，到电脑灯光软件打开填灯光值

## 网页版

`web/index.html` 是单文件版，浏览器直接打开即可用，数据存浏览器 localStorage。

## 安卓 APK 构建

原生壳是手写 WebView（`app/`），不用 Gradle，手动链构建：

需要 JDK 17+、Android SDK（`platforms;android-34`、`build-tools;35.0.0`）。

```bash
export ANDROID_SDK=~/Android/Sdk   # 按实际路径
export KEYSTORE_PASS=你的签名密码   # 首次构建自动生成 cue-markerer.keystore
./build.sh                          # 产物 dist/cue-markerer.apk
```

包名 `com.hass.cuemarker`，minSdk 26 / targetSdk 34。安装时需允许「未知来源」。
keystore 和密码不要提交到仓库（已在 `.gitignore` 排除）。

## 目录

```
app/        安卓工程源码（WebView 壳 + assets/index.html）
web/        单文件网页版
docs/       .shw 格式逆向说明
examples/   示例 .shw 文件
build.sh    APK 构建脚本
```

## License

MIT，作者 hass。
