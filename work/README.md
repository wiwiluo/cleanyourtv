# SY900Pro（电信版）CleanYourTV 改造记录

日期：2026-12-30　设备：SY900Pro / RK3528 / 2+8G / Android 9 (SDK 28) / `192.168.31.201:5555`
仓库：`cleanyourtv`（Gathin23/cleanyourtv），按 `PROMPT.md` 流程执行。

## 现在是什么状态

- 默认 HOME：`com.gathin.tvhome`（CleanYourTV 桌面），开机直接进入。
  已验证：重启后 `logcat` 显示 `START ... HOME ... cmp=com.gathin.tvhome/.MainActivity`。
- 当贝桌面 `com.dangbei.tvlauncher`：已 `pm disable-user` 停用（仍安装、数据保留，可随时启用）。
- Dock 4 格：云视听小电视 → 设置 → 媒体中心 (`com.rockchips.mediacenter`) → VidHub (`com.oumi.utility.media.hub`)。
- 网格第二行：ZNAdbSettings、媒体中心 (`com.droidlogic.mediacenter`)、当贝市场。
- 共停用 16 个包（15 个来自清理 + 当贝桌面）。
- ADB：由 ZNAdbSettings 勾选开启，**重启后自动关闭**。

## 本目录文件

| 文件 | 用途 |
|---|---|
| `work/debloat.txt` | 停用清单（`tools/disable.sh` 用，已应用，记录在 `~/.cleanyourtv/`） |
| `work/build-and-install.sh` | 改完 `config.xml` 后重新编译 + 安装（带好 JAVA_HOME / ANDROID_HOME / TV_HOST） |
| `backup/` | 改动前快照：包列表、getprop、settings、home；`backup/restore.sh` 一键恢复全部 |
| `shots/` | 各步验证截图 |
| `launcher/app/src/main/res/values/config.xml` | 本机配置：`dock_apps`、`live_tv_package`（清空）、`library_apps` |

## 停用的包（16 个）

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

**保留没动**：讯飞语音 / 遥控器语音控制（`com.iflytek.xiri`、`com.iflytek.xiri2.system`、
`ctc.android.smart.terminal.voicectrl/voicekeepalive`）、Miracast（`com.droidlogic.miracast`、`com.rockchip.wfd`）、
两个媒体中心、`com.android.smart.terminal.settings`（预装设置）、输入法、BLE 遥控
（`com.changhong.bleaidl`）、`android.rockchip.update.service`、FactoryModeManager、StandbyDialog 等。

## 怎么恢复任何一个应用

单个恢复（在 `cleanyourtv` 目录下）：

```bash
TV_HOST=192.168.31.201 tools/venv/bin/python -I tools/tv.py "pm enable --user 0 <包名>"
```

- 有 leanback 入口的应用会直接回到桌面列表；没有的（如 `com.android.smart.terminal.settings`、
  `com.zn.adb_settings`）已经写进 `config.xml` 的 `library_apps`，enabled 后就会显示在网格里。
- 其它没有 leanback 入口的应用：把包名加进 `config.xml` 的 `library_apps`，跑 `./work/build-and-install.sh`。

**全部恢复**（回到改造前：当贝桌面为 Home、所有包恢复 enabled、动画缩放还原）：

```bash
./backup/restore.sh
```

只恢复当贝桌面：

```bash
TV_HOST=192.168.31.201 tools/venv/bin/python -I tools/tv.py "pm enable --user 0 com.dangbei.tvlauncher"
TV_HOST=192.168.31.201 tools/venv/bin/python -I tools/tv.py "cmd package set-home-activity --user 0 com.dangbei.tvlauncher/com.dangbei.launcher.ui.main.MainActivity"
```

## 怎么改 Dock（应用 / 顺序 / 列数）

- **在电视上调顺序**：遥控器长按「设置」按钮 → 简洁桌面设置 → 「调整应用顺序」（排序模式）。
  按确定拿起一个应用，方向键移动，确定或返回放下；按返回退出即保存到
  `/data/data/com.gathin.tvhome/files/order.txt`。想回到 `config.xml` 的默认顺序：
  `adb -s 192.168.31.201:5555 shell "rm -f /data/data/com.gathin.tvhome/files/order.txt"` 然后重启桌面。
- **改默认 Dock 应用**：编辑 `launcher/app/src/main/res/values/config.xml` 里的 `dock_apps`（顺序即显示顺序，
  没安装的会跳过），然后 `./work/build-and-install.sh`。`columns` 是每行/ Dock 列数（现在 4）。
- **让非 TV 应用出现在桌面**：把包名加进 `config.xml` 的 `library_apps` 再 `./work/build-and-install.sh`
  （现在里面有 `com.android.smart.terminal.settings` 和 `com.zn.adb_settings`）。

## 换壁纸

用仓库自带的主题（会重启桌面）：

```bash
TV_HOST=192.168.31.201 tools/theme.sh themes/aurora     # 主题见 themes/README.md，如 aurora / cinematic / dock-glass ...
TV_HOST=192.168.31.201 tools/theme.sh --reset           # 回到 config.xml 内置样子
```

自己放一张壁纸：建一个主题目录（或在仓库外任意目录），放 `config.json`（可只写 `{}` 或从 `themes/default/config.json` 复制）
和 `wallpaper.jpg`（1920×1080、画面偏暗效果最好），然后
`TV_HOST=192.168.31.201 tools/theme.sh <你的主题目录>`。也可以直接在电视的桌面设置里选壁纸。

## ADB 说明

- ZNAdbSettings 的开关是**临时的**：重启后 5555 自动关闭。重启后要用 ADB：
  在新桌面网格里打开 **ZNAdbSettings** → 勾选「打开 ADB 调试模式」→
  `adb connect 192.168.31.201:5555`（`adb root` 也可用）。
- 本机 `ro.adb.secure=0`：5555 开着时同一局域网任何设备无需授权即可连，不用时重启盒子即可关闭。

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

## 待办 / 想法：视频壁纸（2026-12-31 记录，未部署）

- 主仓库 launcher **不支持**视频壁纸（只画静态 JPEG/PNG/WebP 壁纸，"A video is not a wallpaper"）；`wallpaper_motion`（静图动效）也不在当前 master。
- 社区 fork `dev-bhaskar8/cleanyourtv` 的 `wallpaper-video` 分支支持 `wallpaper_video`：
  主题目录放 `wallpaper.mp4` + `config.json` 设 `"wallpaper_video": true`（静音循环，静图做首帧/兜底，Home 不可见时暂停，内存紧张时释放，无额外权限）。
  作者在 Sony BRAVIA 4K VH22（Google TV 12 / 3GB，约 30MB PSS）测过；本机 Android 9 / 2GB 未验证。
  分支已确认可 `git ls-remote` 到（commit 5536559…）。试法：拉该分支 → 合入本机 config.xml → 重编译安装 → `tools/theme.sh <带 mp4 的主题>`；
  失败可用当前 master 重编恢复。
- 另：`uniform_tiles=true` 主题试过，效果不满意，已 `tools/theme.sh --reset` 还原（`work/theme-uniform/` 还留着那个 config.json 可复用）。

## 应用库（2026-12-31 开启）

- 主题 `work/theme-library/config.json` = `{"app_library": true}` 已推送：桌面最后一行下方出现「应用库」胶囊，按 ↓ 到底 → OK 打开。
  未添加到主屏幕的应用排在前面（按 OK 添加），已添加的带 ✓（按 OK 打开）；长按 OK 有 打开/添加到主屏幕/移除/应用信息；返回键关闭。
- 库里的 15 个：未添加 8 个（115生活、投屏、AmtIptv、BLE_AIDL、dialogtest、MarketRecovery、My Application、WifiDisplay）
  + 已在主屏 7 个。`小翼语音助手`(voicectrl) 不在库中（activity 未导出被过滤），要上桌面只能写进 config.xml 的 `library_apps`。
- 要关掉应用库入口：`TV_HOST=192.168.31.201 tools/theme.sh --reset`（已选的桌面快捷方式仍保留）。

## 应用磁贴图标（2026-12-31 换）

图标取自 Aerial（aerial-tv 仓库）的在线图标库 `https://aerial.qust.me/icons/`（640×360 PNG，16:9，正好匹配 CleanYourTV 的 180×101dp 磁贴）：

| 文件（`launcher/app/src/main/res/drawable-nodpi/`） | 绑定包名（`config.xml` 的 `app_banners`） | 来源 |
|---|---|---|
| `banner_dangbeimarket.png` | `com.dangbeimarket` 当贝市场 | aerial 图标库（dangbei 源） |
| `banner_vidhub.png` | `com.oumi.utility.media.hub` VidHub | le5inioo（MIT） |
| `banner_yst.png` | `com.xiaodianshi.tv.yst` 云视听小电视 | le5inioo（MIT） |
| `banner_settings.png` | `com.android.smart.terminal.settings` 设置（借用 `com.android.tv.settings` 的通用设置图） | le5inioo（MIT） |
| `banner_cast.png` | `com.droidlogic.miracast` 投屏（借用的当贝投屏图） | aerial 图标库（dangbei 源） |

- 图标库里**没有** `115生活`（com.yyw.box.androidclient）、`ZNAdbSettings`（com.zn.adb_settings）、`WifiDisplay`（com.rockchip.wfd）、`媒体中心` 的图标，仍用各自 App 自带图标。
- 想换回去：删掉 `config.xml` 里 `app_banners` 对应那行，重跑 `./work/build-and-install.sh`。
- 备注：应用加了 5 张图后 APK 从 641KB 涨到 1.14MB。
