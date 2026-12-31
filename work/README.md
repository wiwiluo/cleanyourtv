# SY900Pro（电信版）CleanYourTV 改造记录

日期：2026-12-30 起（2026-12-31 多次调整）　设备：SY900Pro / RK3528 / 2+8G / Android 9 (SDK 28) / `192.168.31.201:5555`　显示：Sony 55X8000B（4K）

本地目录（`/Users/eatta/Software/tools/SY900Pro/`）：

| 目录 | 说明 |
|---|---|
| `cleanyourtv/` | 上游 Gathin23/cleanyourtv 的克隆（基线 + 早期未提交改动；**不是**现在盒子上的版本） |
| `cleanyourtv-video/` | git worktree，分支 `video-wip`：main + `wallpaper_motion` / `wallpaper_video` 两个 cherry-pick + SurfaceView 修复 + 本机 config.xml。**盒子上装的 launcher 是从这里编译的**；后续改桌面也在这里编 |
| `cleanyourtv-fork/` | 用户 fork `git@github.com:wiwiluo/cleanyourtv.git` 的克隆。已推 2 个提交（`5e6232f3` feat: SY900Pro launcher config, dock apps and tile icons；`09499689` docs: SY900Pro device notes, debloat list, themes and restore script）。之后的图标/视频壁纸改动还没合并进这个克隆 |
| `assets/` | 用户提供的图标（settings/115/ZNAdbSettings/touping/media）与视频（`dunhuang-wandeng.mp4` AV1 1080p 原片、`pixar-penguin-4k60.mp4` 原生 4K60 HEVC） |

## 现在是什么状态（2026-12-31 23:30）

- 默认 HOME：`com.gathin.tvhome`（CleanYourTV 桌面，来自 `cleanyourtv-video` 的构建），开机直接进入。
- 当贝桌面 `com.dangbei.tvlauncher`：已 `pm disable-user` 停用（仍安装、数据保留，可随时启用）。
- **UI 是 4K 渲染**：`wm size 3840x2160` + `wm density 480`（override，重启保留）。
  盒子 HDMI 输出本来就是 3840×2160@60，原先 Android 只按 1920×1080@240dpi 渲染再由 HWC 放大到 4K；现在 HWC 里 `src 3840x2160 → dst 3840x2160`，截图也是 3840×2160。恢复 1080p：`adb shell wm size reset; adb shell wm density reset`。
- **壁纸**：静态 4K 壁纸 `wallpaper.jpg` = 用户给的 GUNDAM 图（`assets/GUNDAM.png` 3840×2160 RGBA 转 JPEG 2.1MB，本地副本 `cleanyourtv-video/work/theme-gundam/wallpaper.jpg`）；之前敦煌视频壁纸的帧已删。**视频壁纸功能已实现但当前关闭**（4K 视频 + 4K UI 时盒子有点卡），视频文件留在本地，放回 `wallpaper.mp4`（可加 `wallpaper.jpg` 做首帧）就播（见下文「4K 与视频壁纸」）。
- **背景光晕 `ambient_glow` 已关闭**（`config.xml` 里设为 `false`）：原来选中/切换 App 时整个背景会被染成该 App 的主色（YouTube 红、云视听粉…），现在壁纸颜色固定不再随选中 App 变化。
- **桌面布局**（TV 上保存的 `order.txt`，5 列、24 小时制时钟，在 Launcher settings 里调的）：
  Dock 行：VidHub → 云视听小电视 → 115网盘(115生活) → ZNAdbSettings → 当贝市场；
  网格：设置、媒体中心 (`com.rockchips.mediacenter`)、投屏 (`com.droidlogic.miracast`)。
- **停用 25 个包、启用 45 个**（清单见下）。语音相关（讯飞 / 小翼语音）已按用户要求全部停用；投屏只保留 `com.droidlogic.miracast`（停用 WifiDisplay）。
- **Wi-Fi 图标**（右上角）：默认打开安卓 TV 原生设置「网络和互联网」（`com.android.tv.settings/.connectivity.NetworkActivity`）——系统里为 `android.settings.WIFI_SETTINGS` 选了「始终」的默认打开方式。右上角「设置」齿轮和桌面「设置」磁贴仍打开电信定制设置 `com.android.smart.terminal.settings`。
- ADB：由 ZNAdbSettings 勾选开启，**重启后自动关闭**。

## 本目录文件

| 文件 | 用途 |
|---|---|
| `work/debloat.txt` | 批量停用清单（`tools/disable.sh` 用，11 个，记录在 `~/.cleanyourtv/`）；**不要改**，改了记录文件名哈希会对不上 |
| `work/build-and-install.sh` | 改完 `config.xml` 后重新编译 + 安装（带好 JAVA_HOME / ANDROID_HOME / TV_HOST） |
| `backup/` | 改动前快照：包列表、getprop、settings、home；`backup/restore.sh` 一键恢复全部（只覆盖改造前 4 个 + debloat 11 个 + 当贝，之后手动停用的不在记录里） |
| `shots/` | 各步验证截图 |
| `launcher/app/src/main/res/values/config.xml` | 本机配置：`dock_apps`、`live_tv_package`（清空）、`library_apps`、`app_banners`（8 个磁贴图）、`wallpaper_video`（true） |
| `cleanyourtv-video/work/theme-dunhuang/` | 4K 视频壁纸文件（`wallpaper_h264_4k.mp4` 88MB、`wallpaper.jpg` 帧） |

## 停用的包（25 个）

**A. 改造前手动冻结的电信组件（4 个，不在 disable.sh 记录里，恢复见 `backup/restore.sh` 第 1 步）**

| 包 | 是什么 |
|---|---|
| `com.staryea.sclauncher` | 电信 IPTV 桌面 |
| `com.android.amt.setupwizard` | 开机向导 (SCDX-CloudSTB-Setupwizard) |
| `com.changhong.selfupdate` | 长虹 OTA 在线升级 |
| `com.amt.itms` | TR-069 远程管理 |

**B. `work/debloat.txt`（11 个，用 `tools/disable.sh` 应用）**

| 包 | 是什么 |
|---|---|
| `com.staryea.scadshow` | IPTV 广告 / 屏保 |
| `com.amt.amtupgrade` | AMT 升级服务 |
| `com.amt.message.scdx` | SCDX 消息推送 / 应用升级 |
| `com.amt.myapplication` | SCDX-BSweb 门户 |
| `com.androidmov.tr069` | 第二个 TR-069 客户端 |
| `com.ch.telcom.ctei` | 电信终端信息 CTEI 服务 |
| `com.ctg.itrdc.clouddesk` | 天翼云桌面 |
| `com.changhong.debugtoolkit` | 长虹调试工具箱 |
| `com.realtek_rfmp` | Realtek WiFi 测试（本机 WiFi 是 UWE5621DS，用不上） |
| `com.ixia.ixchariot` | IxChariot 网络测试 Endpoint |
| `com.rockchip.iptv` | StartIptvService，开机自启 IPTV |

**C. 当贝桌面（1 个）**：`com.dangbei.tvlauncher`（新桌面接管 Home 后停用）

**D. 2026-12-31 手动 `pm disable-user`（9 个，不在 `debloat.txt` 记录里；恢复：`pm enable --user 0 <包名>`）**

| 包 | 是什么 | 停用原因 |
|---|---|---|
| `com.droidlogic.mediacenter` | 绿色图标的 SCDX 媒体中心（DLNA/AirPlay 媒体服务器 + 播放器，开机自启常驻） | 与 `com.rockchips.mediacenter`（Rockchip 本地 / SMB·NFS 媒体中心）同名「媒体中心」；两者都声明 LEANBACK_LAUNCHER，桌面会列出两个 |
| `com.android.smart.terminal.iptvdata` | AmtIptv（电信 IPTV，system uid 常驻） | 不用 IPTV |
| `com.rk.aud` | RK 音频/编解码测试程序（应用库显示 "My Application"） | 测试程序 |
| `android.rockchip.update.service` | 系统升级（Rockchip OTA） | 阻断 OTA，避免覆盖改造 |
| `com.rockchip.wfd` | WifiDisplay（Rockchip Miracast 工具，Miracast 源端搜索/配对） | 与「投屏」(`com.droidlogic.miracast`) 重复，保留后者 |
| `com.iflytek.xiri` | 讯飞语音 | 用户要求停用语音 |
| `com.iflytek.xiri2.system` | SystemXiri 服务 | 同上 |
| `ctc.android.smart.terminal.voicectrl` | 小翼语音助手 / 语音控制 | 同上 |
| `ctc.android.smart.terminal.voicekeepalive` | 语音保活 | 同上 |

停用备注：
- `iptvdata` 和 `xiri2.system` 是 system 进程，`pm disable-user` 后进程可能残留，需 `am force-stop <包名>`。
- `/system/bin/xiriservice`（进程 `xirisvc2.5.0.11258`，root 原生守护进程）不是 App 包，`pm` 禁不了，仍会在后台待着（占用很小）。
- **必须保持启用：`com.example.dialogtest`（CH_StandbyDialog，应用库显示 "dialogtest"）** —— 系统电源键短按在 `PhoneWindowManager.powerPress` 里直接启动 `com.example.dialogtest/.MainActivity` 弹「重启 / 关机 / 熄屏」菜单。2026-12-31 曾误把它当测试弹窗停用，结果**遥控器电源键按了没反应**（logcat `ActivityNotFoundException: Unable to find explicit activity class {com.example.dialogtest/.MainActivity}`）；已 `pm enable --user 0 com.example.dialogtest` 恢复。不要再停用它。（这就是停用数 25 而不是 26 的原因。）

**保留没动**：Rockchip 媒体中心 (`com.rockchips.mediacenter`)、电信定制设置 (`com.android.smart.terminal.settings`)、安卓 TV 原生设置 (`com.android.tv.settings`)、AOSP 设置 (`com.android.settings`)、遥控器输入法 (`com.amlogic.inputmethod.remote`，**目前唯一输入法，别禁**)、BLE 遥控 (`com.changhong.bleaidl`)、投屏 (`com.droidlogic.miracast`)、ZNAdbSettings (`com.zn.adb_settings`)、dialogtest、用户应用（当贝市场、VidHub、云视听小电视、115生活、CleanYourTV）以及全部 AOSP 核心包。

## 怎么恢复任何一个应用

单个恢复（在 `cleanyourtv-video` 或 `cleanyourtv` 目录下都可，路径用各自 venv）：

```bash
TV_HOST=192.168.31.201 tools/venv/bin/python -I tools/tv.py "pm enable --user 0 <包名>"
```

- 有 leanback 入口的应用会直接回到桌面列表；没有的（如 `com.android.smart.terminal.settings`、
  `com.zn.adb_settings`）已经写进 `config.xml` 的 `library_apps`，enabled 后就会显示在网格里。
- 其它没有 leanback 入口的应用：把包名加进 `config.xml` 的 `library_apps`，跑 `./work/build-and-install.sh`。

**全部恢复**（回到改造前：当贝桌面为 Home、改造前停用的包恢复 enabled、动画缩放还原；不含之后手动停用的 9 个）：

```bash
./backup/restore.sh
```

只恢复当贝桌面：

```bash
TV_HOST=192.168.31.201 tools/venv/bin/python -I tools/tv.py "pm enable --user 0 com.dangbei.tvlauncher"
TV_HOST=192.168.31.201 tools/venv/bin/python -I tools/tv.py "cmd package set-home-activity --user 0 com.dangbei.tvlauncher/com.dangbei.launcher.ui.main.MainActivity"
```

## 怎么改 Dock / 桌面顺序 / 列数

- **在电视上调顺序**：遥控器长按「设置」按钮 → 简洁桌面设置 → 「调整应用顺序」（排序模式）。
  按确定拿起一个应用，方向键移动，确定或返回放下；按返回退出即保存到
  `/data/data/com.gathin.tvhome/files/order.txt`。想回到 `config.xml` 的默认顺序：
  `adb -s 192.168.31.201:5555 shell "rm -f /data/data/com.gathin.tvhome/files/order.txt"` 然后重启桌面。
- **列数/时钟格式/壁纸透明度等**：在 Launcher settings 里调，保存在
  `/data/data/com.gathin.tvhome/files/../shared_prefs/launcher_settings.xml`（现在是 `columns=5`、`clock_format=24`）。
- **改默认 Dock 应用**：编辑 `cleanyourtv-video/launcher/app/src/main/res/values/config.xml` 的 `dock_apps`
  （顺序即显示顺序，没安装的会跳过），然后重编译。
- **让非 TV 应用出现在桌面**：把包名加进 `config.xml` 的 `library_apps` 再重编译（现在有
  `com.android.smart.terminal.settings`、`com.zn.adb_settings`）。
- ⚠️ **推 theme（`tools/theme.sh`）或 `--reset` 会重置电视上的这些选择**：工具会更新 `theme_revision`，
  launcher 的 `Config.syncThemeChoices` 发现主题签名变了就会清掉 `columns`、`clock_format`、
  `wallpaper_choice`、`dock_opacity`、`rows_below_dock` 等 on-TV 设置。现在 TV 上的 `config.json` 还是
  `{"app_library": true}`（`theme_revision` = `b68fcd2d2b924c81a0f051f0c4e327d8`），刻意没有再推过主题。

## 应用库（2026-12-31 开启）

- `/sdcard/Android/data/com.gathin.tvhome/files/config.json` = `{"app_library": true}`：桌面最后一行下方出现「应用库」胶囊，按 ↓ 到底 → OK 打开。
  未添加到主屏幕的应用排在前面（按 OK 添加），已添加的带 ✓（按 OK 打开）；长按 OK 有 打开/添加到主屏幕/移除/应用信息；返回键关闭。
- 很多当初库里的入口对应的包现已停用（AmtIptv、dialogtest、My Application、WifiDisplay 等不再出现）；BLE_AIDL、MarketRecovery、投屏等还在。
  `小翼语音助手`(voicectrl) 的 activity 未导出且包已停用。
- 要关掉应用库入口：`TV_HOST=192.168.31.201 tools/theme.sh --reset`（会清 on-TV 选择，见上）。

## 应用磁贴图标（2026-12-31 换了两批）

`launcher/app/src/main/res/drawable-nodpi/` 里的 `banner_*` 图 + `config.xml` 的 `app_banners` 绑定（"包名=drawable 名"）：

| 文件 | 绑定包名 | 来源 |
|---|---|---|
| `banner_dangbeimarket.png` | `com.dangbeimarket` 当贝市场 | Aerial 图标库（dangbei 源） |
| `banner_vidhub.png` | `com.oumi.utility.media.hub` VidHub | le5inioo（MIT） |
| `banner_yst.png` | `com.xiaodianshi.tv.yst` 云视听小电视 | le5inioo（MIT） |
| `banner_settings.png` | `com.android.smart.terminal.settings` 设置 | 用户提供 `assets/settings.png`（替换了原 Aerial 图） |
| `banner_115.png` | `com.yyw.box.androidclient` 115生活 | 用户提供 `assets/115.png`（115网盘） |
| `banner_znadb.png` | `com.zn.adb_settings` ZNAdbSettings | 用户提供 `assets/ZNAdbSettings.png` |
| `banner_touping.png` | `com.droidlogic.miracast` 投屏 | 用户提供 `assets/touping.png`（替换了 `banner_cast.png`） |
| `banner_media.png` | `com.rockchips.mediacenter` 媒体中心 | 用户提供 `assets/media.png` |

- Aerial 图标库地址：索引 `https://aerial.qust.me/icons/index.json`，图在 `https://aerial.qust.me/icons/p/<pkg>-<hash>.png`（640×360 PNG；`/icons/` 根路径 404 没有目录页；本地画廊页面曾生成在 `aerial-icons-gallery.html` 的旧位置，现在没带过来）。
- 想换回默认图标：删掉 `config.xml` 里 `app_banners` 对应那行，重编译。

## 4K UI 与视频壁纸（2026-12-31 晚）

### 4K UI

- 盒子的 HDMI 输出本来就是 3840×2160@60（`vendor.hwc.resolution_mode=3840x2160p60`），原先 Android 框架按 1920×1080@240dpi 渲染、HWC 放大到 4K 输出。
- 用 `wm size 3840x2160` + `wm density 480` 后，系统按 3840×2160 渲染（dp 尺寸不变 → 桌面布局比例不变，字和磁贴变细）。验证：`/sys/kernel/debug/dri/0/summary` 里 `src 3840x2160 → dst 3840x2160`，截图 3840×2160。
- 代价：内存/GPU 上升（无视频时桌面 PSS ~77MB，空闲内存 300MB+）。用户体感：4K UI + 静态 4K 壁纸比带 4K 视频时流畅很多（「好多了」）。
- 恢复 1080p UI：`adb shell wm size reset; adb shell wm density reset`（这两条是 Settings 里持久化的 override，重启仍保留）。

### 视频壁纸（已实现，当前关闭）

- 代码：fork `dev-bhaskar8/cleanyourtv` 的 `wallpaper-video` 分支，两个提交 cherry-pick 到 main 之上：
  `fc2a0e16 Launcher: wallpaper_motion` + `073dd8f1 Launcher: wallpaper_video`，在 worktree `cleanyourtv-video`（分支 `video-wip`，commit `073dd8f1`）。
  冲突解决：`MainActivity.onDestroy`（保留本机 `getApplicationContext()` 并加 `wallpaperVideo.close()`）、`tools/theme.sh`（按现在的 `put_on`/`stopped` 错误处理结构加 `wallpaper.mp4` 的推/删）。
- **本机修复（原分支的 TextureView 在 4K 下黑屏）**：
  1. 4K 硬解输出 AFBC YUV buffer，Mali GPU 不能把这种纹理采样给 TextureView（logcat：`mali_so ... map hal_format_of_afbc_yuv(26) buffer to a dummy_mali_image`）→ 4K 视频只有黑屏。
     试过 `setprop sys.video.afbc 0`：AFBC 映射日志消失但仍黑屏，且重启失效。
  2. 把 `WallpaperVideo.java` 改成 **SurfaceView**（`SurfaceHolder.Callback` 代替 `SurfaceTextureListener`；`MediaPlayer.OnInfoListener` 收到 `MEDIA_INFO_VIDEO_RENDERING_START (3)` 时 `setHidden(true)` 隐藏静图）；`WallpaperPlayer.setHidden()` 同时把 root 背景设为透明（`root.setBackground(null)`），让 SurfaceView 透出来。显示硬件直接合成，4K 正常显示。
     注意：SurfaceView 是独立硬件图层，`screencap` 只截 UI 层，截不到视频画面（截图里看是纯背景色，但电视上在播）。
- **开启方式**：`config.xml` 里 `<bool name="wallpaper_video">true</bool>` 已经编译进 APK（没改 `config.json`，因此没有触发 on-TV 设置重置）；只要
  `/sdcard/Android/data/com.gathin.tvhome/files/wallpaper.mp4` 存在就会播放（静音循环，Home 不可见时暂停，内存紧张时释放，有 `wallpaper.jpg` 做首帧/兜底）。
  放了 mp4 后重启桌面：`adb shell am force-stop com.gathin.tvhome; adb shell am start -a android.intent.action.MAIN -c android.intent.category.HOME`。
- **关闭方式**：`adb shell rm -f /sdcard/Android/data/com.gathin.tvhome/files/wallpaper.mp4` 后重启桌面（当前就是这个状态）。静态壁纸仍由 `wallpaper.jpg` 显示。
- **视频文件**：
  - `cleanyourtv-video/work/theme-dunhuang/wallpaper_h264_4k.mp4`（= `wallpaper.mp4`）：敦煌万灯，4K H.264 High@5.1 30fps，CRF22/maxrate 16M，无音轨，88MB（从 1080p AV1 原片 lanczos 放大）。
  - `assets/pixar-penguin-4k60.mp4`：原生 4K HEVC Main 60fps，19.9s，7.9MB（实测也能播）。
  - `assets/dunhuang-wandeng.mp4` 原片是 AV1 1080p——盒子 `/vendor/etc/media_codecs.xml` 没有 AV1 解码器，不能直接放。
  - 4K 解码能力（`/vendor/etc/media_codecs_performance.xml`）：AVC 4K 30fps、HEVC 4K 60-80fps 硬解。
- **卡顿结论**：4K UI + 4K 视频播放时 2GB 的盒子有点卡（4K 解码/合成 + 4K UI 合成同时吃资源），所以当前只留 4K UI + 静态 4K 壁纸；视频壁纸以后想用可随时放回。

### 重新编译 launcher

```bash
cd /Users/eatta/Software/tools/SY900Pro/cleanyourtv-video
GRADLE_OPTS="-Dorg.gradle.workers.max=2" ./work/build-and-install.sh    # 或 export JAVA_HOME/ANDROID_HOME/TV_HOST 后跑 launcher/build-and-install.sh
```

- 需要 JDK 21（`/opt/homebrew/opt/openjdk@21/libexec/openjdk.jdk/Contents/Home`）、Android SDK（`/opt/homebrew/share/android-commandlinetools`，platform 34 / build-tools 34.0.0）、本机代理 127.0.0.1:7897（已写在 `~/.gradle/gradle.properties`）。
- worktree 的 `tools/venv` 是指向 `cleanyourtv/tools/venv` 的符号链接。
- 装上新 APK 不会丢电视上的 `order.txt` / `launcher_settings.xml`（同包升级）。
- 构建脚本会把 APK 用 `pm install -r` 装上并确认 Home 仍是 `com.gathin.tvhome`；不会动任何停用包。

## 电源键与待机菜单

- 遥控器电源键短按 → `PhoneWindowManager.powerPress` → 启动 `com.example.dialogtest/.MainActivity`（CH_StandbyDialog，全屏弹「重启 / 关机 / 熄屏（倒计时）」菜单，背景是当前画面）。
- **停用 `com.example.dialogtest` 会导致电源键无反应**（2026-12-31 踩过，已恢复启用）。
- 桌面里长按「设置」→ 菜单里的「重启」用 `GLOBAL_ACTION_POWER_DIALOG`（`power_menu_via_settings` 未开启）。

## ADB 说明

- ZNAdbSettings 的开关是**临时的**：重启后 5555 自动关闭。重启后要用 ADB：
  在新桌面网格里打开 **ZNAdbSettings** → 勾选「打开 ADB 调试模式」→
  `adb connect 192.168.31.201:5555`（`adb root` 也可用）。
- 本机 `ro.adb.secure=0`：5555 开着时同一局域网任何设备无需授权即可连，不用时重启盒子即可关闭。
- 本机经常用 root adb 直接 `adb push` 到 `/sdcard/Android/data/com.gathin.tvhome/files/`（文件属主会自动是 u0_a31，launcher 可读）。

## 广告过滤 DNS（已开启，2026-12-31）

- 这台网络封了 DoT（853），Android 的 Private DNS 方案用不了（AdGuard 的 853 不通，已回滚为默认 `opportunistic`）。
- 实际生效方式：盒子的 Wi-Fi（`77huanhuan-5G`）改成**静态 IP + AdGuard DNS**：
  IP `192.168.31.201`、网关 `192.168.31.1`、前缀 `24`、DNS1 `94.140.14.14`、DNS2 `94.140.15.15`。
  验证：`dumpsys connectivity` 里 `DnsAddresses: [94.140.14.14,94.140.15.15]`；
  广告域名 `doubleclick.net` / `pagead2.googlesyndication.com` 解析到 `127.0.0.1` 被拦，普通域名正常；
  云视听小电视、当贝市场打开正常。
- 局限：**拦不了 YouTube 等同一域名下的视频广告**；某些应用把统计/广告域名解析到 0.0.0.0 后会报连接失败（正常现象）。
- 取消/恢复：电视 设置 → 网络 → 无线 → `77huanhuan-5G` → 修改网络 → IP 改回「DHCP/自动」，或 DNS 改回自动。
- 注意：静态 IP 后盒子固定占 `.201`，如果路由器 DHCP 把 `.201` 再分给别的设备会冲突——可在路由器里把 `.201` 绑定给盒子 MAC，或把静态 IP 改到 DHCP 池以外。
- 备选：日后网络不再封 853 时，可改回 Private DNS：`settings put global private_dns_specifier dns.adguard-dns.com` + `settings put global private_dns_mode hostname`（撤销：`private_dns_mode opportunistic`）。

## 其它备忘

- `uniform_tiles=true` 主题试过，效果不满意，已 `tools/theme.sh --reset` 还原（`work/theme-uniform/` 还留着那个 config.json）。
- 晚上 23:xx 用户重启过一次盒子（本次文档更新时）——重启后 ADB 会关闭，需要时用 ZNAdbSettings 重新打开。
- 2026-12-31 晚已把 `cleanyourtv-video` 的改动合进 `cleanyourtv-fork` 并推送到 GitHub `wiwiluo/cleanyourtv` main：`014e2532` 用户图标、`1b6dcc54`/`ba339ffc` 原分支两个提交、`abf5c911` SurfaceView 修复 + 开启 `wallpaper_video`、`712ca051` 文档；fork 的 `work/README.md` 就是本文件。
