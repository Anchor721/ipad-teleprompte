# 提词器（Teleprompter）— iPad / iPhone 通用提词 App

![App 图标](Teleprompter/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png)

一款用 SwiftUI 编写的原生 iOS 提词器 App，专为 iPad 大屏优化，同时兼容 iPhone。
适合口播视频、直播、课程录制、演讲等需要看稿的场景。

## 功能

- **多脚本管理**：新建、编辑、删除提词稿，本地自动保存，带一份示例稿。
- **自动滚动提词**：按设定速度平滑上滚，读完自动停止。
- **随时调速**：控制面板上的滑块可在播放中实时调整速度。
- **字号调节**：24–140 pt，播放中也能用加减号快速调整。
- **镜像模式**：左右镜像 / 上下镜像，用来搭配提词器玻璃或分光镜。
- **手动拖动**：在提词界面上下拖动即可定位到任意段落。
- **开始倒计时**：可选的 3-2-1 倒计时，方便收起手再开讲。
- **沉浸全屏**：隐藏状态栏和 Home 指示条，播放时自动隐藏控制面板，轻点屏幕再唤出。
- **保持亮屏**：提词界面会阻止屏幕自动锁定。
- **深色界面**：默认深色外观，黑底白字，长时间阅读不刺眼。
- **对齐方式**：居中 / 左对齐可选。
- **蓝牙遥控**：支持通用蓝牙翻页器 / 键盘 / 自拍遥控器（空格、回车、方向键、
  Page Up / Page Down 等）以及 MFi / Xbox / PlayStation 蓝牙手柄。

## 环境要求

- 生成 `.ipa`：**没有 Mac 也能做**，用下面的 GitHub Actions 免费云编译；
  有 Mac 时用 **Xcode 16 或更新版本**本地编译（工程使用了 Xcode 16 的文件夹同步功能）。
- 运行设备：iPadOS 15.0+ 或 iOS 15.0+ 的 iPad / iPhone
  （已专门适配 **iPadOS 15.8.1 / 19H380**）。

> 说明：本工程在 Windows 上编写，没有在 macOS / Xcode 里实际编译过。
> 代码已避开 NavigationStack、ViewThatFits、scrollContentBackground 等
> iOS 16+ 才有的 SwiftUI 接口，最低部署版本为 iOS 15.0。

## 给 iPad 安装（爱思助手）

爱思助手安装的是 **签名后的 `.ipa`**，而 iOS App 必须用苹果的 Xcode 工具链编译。
这个工程已经带了一条自动打包流水线，**没有 Mac 也能在 GitHub 上免费云编译出 IPA**，
再交给爱思助手用你的 Apple ID 签名、安装：

- `.github/workflows/build-ipa.yml`：GitHub Actions 工作流，云端编译并产出
  `Teleprompter-unsigned.ipa`。
- `Scripts/build_ipa.sh`：同一套编译打包脚本，本机有 Xcode 时也能直接跑。

> 重要：云编译出来的是**未签名 IPA**，需要用你自己的 Apple ID 签名后才能安装。
> 免费 Apple ID 签名有效期约 **7 天**（同时最多 3 个 App）；付费 Apple 开发者账号
> （99 美元/年）签名有效期约 1 年。过期后重新签名安装即可，提词稿数据会保留在设备上。

### 方案一：GitHub Actions 云编译（没有 Mac 也能用）

1. 注册/登录 [GitHub](https://github.com)，新建一个空仓库（Public 或 Private 都可以）。
2. 解压 `Teleprompter-iPad.zip`，把 **`Teleprompter` 文件夹里面的所有内容**上传到仓库根目录
   （不要把外层文件夹整个拖进去）。仓库根目录最好直接看到：
   `Teleprompter.xcodeproj`、`Teleprompter/`、`Scripts/`、`README.md`，以及隐藏的 `.github/`
   （workflow 也能兼容仓库里多套一层 `Teleprompter/` 的情况）。
   在 GitHub 网页点 `Add file → Upload files`，把文件/子文件夹拖进去，再点 `Commit changes`。
   - 如果仓库里没有出现 `.github/workflows/build-ipa.yml`（有些浏览器/系统会忽略点开头的文件夹），
     在仓库点 `Add file → Create new file`，文件名填 `.github/workflows/build-ipa.yml`，
     把本工程里这个文件的内容原样粘贴进去并提交。提交后推送到 `main` / `master` 会自动开始构建。
3. 推送到 `main` / `master` 会自动触发构建；也可以手动运行：打开 **Actions** 标签页，
   左侧选 `Build unsigned IPA`，点右侧 **Run workflow**，再点绿色按钮。
   - 如果 Actions 页面显示的是 “Suggested for this repository / Get started with GitHub Actions”
     之类的模板推荐，说明仓库里还没有 `.github/workflows/build-ipa.yml`：回到第 2 步用
     `Create new file` 添加即可，**不要点那些模板的 Configure**。
4. 等 3–5 分钟，点进这次运行记录，在页面底部 **Artifacts** 下载
   `Teleprompter-unsigned-ipa`（下载下来是 zip），解压得到 `Teleprompter-unsigned.ipa`。
5. 如果你会用 git：给仓库推一个 `v1.0.0` 这样的 tag，workflow 还会把 IPA 自动挂到
   **Releases** 页面，直接下载更方便：

   ```bash
   git tag v1.0.0
   git push --tags
   ```

> Private 仓库会消耗 GitHub Actions 免费分钟数（macOS runner 按 10 倍计费），
> 一次构建通常 2–5 分钟；Public 仓库的 standard runner 不限额。

### 方案二：有 Mac，本地直接生成

```bash
bash Scripts/build_ipa.sh
# 输出：build/Teleprompter-unsigned.ipa
```

脚本会用 `xcodebuild` 以 Release、arm64 设备架构编译并打成 IPA（关闭签名）。
也可以直接用 Xcode 运行调试，见下一节。

### 用爱思助手签名并安装

1. 在 Windows 电脑安装并打开 [爱思助手](https://www.i4.cn/)，用数据线连接 iPad，在 iPad 上点“信任”。
2. 打开 爱思助手 → **工具箱 → IPA签名**（不同版本入口可能略有差异）。
3. 添加 `Teleprompter-unsigned.ipa`，选择 **Apple ID 签名**，输入 Apple ID、密码，
   按提示完成双重认证（部分情况需要 App 专用密码，按爱思助手提示操作）。
4. 签名成功后按界面按钮安装到 iPad；也可以到 `我的应用` 中导入安装签名后的 IPA。
5. 第一次打开若提示“未受信任的开发者”：
   iPad `设置 → 通用 → VPN与设备管理`，找到对应证书并点“信任”。
6. 若提示需要开发者模式：iPad `设置 → 隐私与安全性 → 开发者模式`，打开并重启设备。
7. 设备需为 iPadOS 15.0 及以上。App 的所有数据都保存在本机，不需要联网。

## 在 Xcode 里运行

1. 把整个 `Teleprompter` 文件夹拷贝到 Mac 上。
2. 双击 `Teleprompter.xcodeproj` 打开工程。
3. 选择模拟器（例如 iPad Air）后按 `⌘R` 运行。
4. 想装到真机：
   - 在 Xcode 中打开 `Teleprompter` target → `Signing & Capabilities`；
   - 在 `Team` 里选择你的 Apple ID 个人团队；
   - 把 `Bundle Identifier` 改成你自己的唯一标识，例如 `com.yourname.Teleprompter`；
   - 连接 iPad，选择设备后运行。首次安装需要在 iPad 的
     `设置 → 通用 → VPN与设备管理` 里信任开发者证书。

### 如果工程打不开（旧版 Xcode 或目录结构异常）

可以手动建工程，代码文件不用改：

1. Xcode → 新建 `App` 工程，Product Name 填 `Teleprompter`，Interface 选 `SwiftUI`，
   Language 选 `Swift`。
2. 删除模板自带的 `ContentView.swift` 和 `TeleprompterApp.swift`。
3. 把本工程的 `Teleprompter/Teleprompter/` 下所有 `.swift` 文件和
   `Assets.xcassets` 拖进新工程（勾选 Copy items if needed，选 Create groups）。
4. 运行。

## 使用说明

1. 打开 App，首页是脚本列表。右上角 `＋` 新建脚本，左上角齿轮进入提词设置。
2. 在编辑页输入或粘贴稿件，点底部「开始提词」进入全屏提词。
3. 提词界面：
   - 底部大按钮：开始 / 暂停；若开启倒计时，开始前会显示 3-2-1。
   - 速度滑块：播放中实时调整滚动速度。
   - `字号 − / +`：调整文字大小。
   - `左右镜像` / `上下镜像`：配合提词器玻璃时开启「左右镜像」。
   - `开头`：回到稿件开头；`退出`：关闭提词界面。
   - 轻点屏幕空白处：显示 / 隐藏控制面板；播放时面板约 3.5 秒后自动隐藏。
   - 上下拖动屏幕：手动定位，拖动时会自动暂停。

### 速度怎么选

速度单位是「点/秒」（文字每秒向上移动多少点）。默认 40，范围 5–200。
字号越大、行距越大，同样字号下每行停留时间越短，所以大字号可以适当调快，
具体以你读起来舒服、不抢拍为准。建议先用示例稿试播一遍再录。

### 蓝牙遥控器 / 键盘 / 手柄

支持两类通用蓝牙控制：

1. **蓝牙键盘 / 翻页器 / 自拍遥控器**（工作在 HID 键盘模式）
2. **蓝牙手柄**（MFi、Xbox、PlayStation 等，通过 GameController 框架）

先在 iPad 的 `设置 → 蓝牙` 里把遥控器或手柄连上，进入提词界面后即可使用，
不需要在 App 内配对。键位也可以在 App 的「提词设置 → 蓝牙遥控器 / 键盘」里查看。

| 按键 | 操作 |
| --- | --- |
| 空格 / 回车 | 播放 / 暂停 |
| ↑ / ↓ | 加快 / 减慢滚动速度（每次 5） |
| ← / → | 后退 / 前进一行 |
| Page Up / Page Down | 后退 / 前进一屏 |
| R / Home | 回到开头 |
| End | 跳到结尾 |
| Esc | 退出提词 |

手柄（被 iPadOS 识别为 MFi / Xbox / PlayStation 等标准手柄时）：A 播放 / 暂停，
十字键或左摇杆 ↑↓ 调速、←→ 定位，LB / RB 翻页，B / Y 显示或隐藏控制面板，X 回到开头。

> 注意：蓝牙自拍遥控器通常有两种模式。相机快门模式只发送“音量键”，
> iOS 会把它当作音量调节，App 无法识别；请把遥控器切到键盘 / 翻页器模式
> （一般会发送空格、回车、方向键或 Page Up / Page Down），或使用支持键盘映射的遥控 App。
>
> 像 MOCUTE-052F 这类小遥控器 / VR 手柄：在 iPad 上把侧面开关拨到 GAME 档后，
> 需要 iPadOS 把它当作键盘（例如摇杆发方向键）或标准游戏手柄，App 才能收到按键。
> 如果它只以普通蓝牙 HID 手柄连接、iPadOS 不转成键盘事件，App 收不到，
> 这是系统层面的限制；这种情况可以改用下面的安卓 4.4 版本来配合它。

## 工程结构

```
Teleprompter/
├── README.md
├── .github/workflows/build-ipa.yml          # GitHub Actions：云端编译出 IPA
├── Teleprompter.xcodeproj/project.pbxproj   # Xcode 工程
├── Scripts/
│   ├── build_ipa.sh                          # 本机 macOS 打包未签名 IPA
│   └── make_icon.py                          # 用 Pillow 重新生成 App 图标
└── Teleprompter/
    ├── TeleprompterApp.swift                 # App 入口
    ├── Models/
    │   ├── Script.swift                      # 脚本模型与示例稿
    │   └── Settings.swift                    # 设置键、默认值、对齐选项
    ├── Store/
    │   └── ScriptStore.swift                 # 脚本增删改与本地持久化
    ├── Remote/
    │   ├── RemoteCommand.swift               # 遥控指令枚举
    │   ├── RemoteKeyView.swift               # 蓝牙键盘 / 翻页器按键接收
    │   └── RemoteController.swift            # 蓝牙手柄监听
    ├── Views/
    │   ├── HomeView.swift                    # 脚本列表 / 空状态
    │   ├── ScriptEditorView.swift            # 编辑页 + 开始提词
    │   ├── PrompterView.swift                # 全屏提词界面
    │   └── SettingsView.swift                # 提词设置
    └── Assets.xcassets/                      # App 图标、强调色
```

数据全部保存在设备本地的 `UserDefaults` 里（键 `teleprompter.scripts.v1`），
不联网、不上传。

## 重新生成图标（可选）

图标已经生成好，一般不需要动。想换配色或样式时，改 `Scripts/make_icon.py`
后在有 Pillow 的环境运行：

```bash
python Scripts/make_icon.py
```

## 可以继续扩展的方向

- iCloud 同步脚本（`NSUbiquitousKeyValueStore` 或 CloudKit）。
- 遥控器按键自定义映射、音量键（相机快门模式）支持。
- 横竖屏自适应排版优化。
- 语音跟读（根据朗读进度自动滚动）。
- 提词稿导入 / 导出 `.txt`。

这些都可以在当前工程上直接扩展，模型和提词界面是解耦的。
