<p align="center">
  <img src="Sources/Assets.xcassets/AppIcon.appiconset/AppIcon.png" alt="WCLab+" width="112" height="112">
</p>

<h1 align="center">WCLab+</h1>

[![Version](https://img.shields.io/badge/version-2.1.0-07C160)](https://github.com/talltze/WCLabPlus/releases/latest)
[![Upstream](https://img.shields.io/badge/based%20on-huami1314%2FWCLab-blue?logo=github)](https://github.com/huami1314/WCLab)
[![Platform](https://img.shields.io/badge/iOS-16.0%2B-black?logo=apple)](#兼容性)
[![SwiftUI](https://img.shields.io/badge/Swift-SwiftUI-orange?logo=swift)](https://github.com/talltze/WCLabPlus)
[![License](https://img.shields.io/badge/license-GPLv3-blue)](LICENSE)

> [!IMPORTANT]
> **开源二改声明**：**WCLab+** 是基于 [huami1314/WCLab](https://github.com/huami1314/WCLab)（原作者：[huami1314](https://github.com/huami1314) / `huamidev`）的开源二次修改版本，严格遵循 **GNU GPL v3** 协议。核心沙盒逃逸通道（`hotd0g` / `worse_query`）、微信实验缓存读写引擎、多开/备份/热更新/彩蛋/铃声/启动图与整体 UI 框架均源自原版 [WCLab](https://github.com/huami1314/WCLab)。欢迎前往原项目点 Star 支持原作者！

## 相对原版 WCLab 的二改新增功能

| 模块 | 新增/增强内容 |
| --- | --- |
| 拍摄变焦与机型白名单 | 自动识别当前设备硬件代号（如 iPhone 16 Pro Max → `iPhone17,2`）并自动匹配光学焦段与最大变焦倍数（覆盖 iPhone 11–18 全系，未知机型支持硬件探测或手动填写/套用预设）；**无损合并**写入 `clicfg_c2c_sight_zoom_factor_control_function_is_support_switch`、`zoom_factors`、`max_zoom_factor` 三个 JSON 键（保留微信原有其他机型配置），同时一键联动开启变焦控件、自动微距、多摄切换过渡、3A 锁定与拍照画质优先级 |
| 动态配置功能开关 | 在原有「首页加号菜单」之外新增 `dynacfg.xml` / `DynaCfg_split.archive` 实用开关页，支持直接开关 `ShowSendOK`（发送成功标记）、`MMEnableChatRoomRemark`（群备注）、`EnableC2CFileAISummary`（聊天文件元宝总结）、`VoiceVOIPSwitch=2`（语音/视频通话并列）、`VOIPCallType=1`、`VoipUseCallKitSwitch=0`、`EnableStereoAudio`（立体声）、`VoiceInputTransInRealTime` / `VoiceNoiseSuppression`、`StatusAllowComment` 等 13 项，支持原始快照精准还原 |
| 微信 8.0.81 扩展清单 | 完整保留原版全部 33 项开关，结合微信 iOS 8.0.81 实测对照表扩充至 **10 大分类、120 项精选开关（221 个独立 `ExptService` 键）**，涵盖新版提醒与 iOS 26 系统闹钟、语音续转/听写/方言、消息批量撤回/原画视频/删好友保留记录、抠图去背景、朋友圈实况图/图片评论/搜索、收藏原图/笔记增强、网页长截图翻译、视频号画中画/后台播放、广告与隐私净化等 |
| 无损合并远程同步 | 点击「同步远程配置」时改为**增量合并**，完整保留所有 WCLab+ 内置二改分类与功能，仅追加远程新增项，不再覆盖回上游精简列表；并新增「恢复内置功能清单」按钮 |
| 反向开关修复与独立共存 | 修复 `value == "0"` 反向开关在无快照关闭时的回写兜底逻辑；采用独立显示名 `WCLab+` 与独立 Bundle ID（`com.talltze.wclabplus`），可与原版 WCLab 共存 |

## 下载与安装

前往 [Releases](https://github.com/talltze/WCLabPlus/releases/latest) 下载：
- **侧载 / 自签**：下载 `WCLabPlus_<版本>.ipa`（默认 `hotd0g` 逃逸通道，无需 App Group；`worse_query` 自动兜底）
- **巨魔（TrollStore）**：下载 `WCLabPlus_<版本>.tipa`（`ldid` 伪签越沙盒权限，直接读写微信容器）
- **纯配置文件**：也可直接下载 Release 中附带的 `WCLabFeatures.json`，导入原版 WCLab 作为远程清单使用

> 写入前请先**彻底退出微信后台**，保持「写入后锁定缓存」开启，重启微信确认生效后再解锁以恢复正常同步。

## 兼容性

继承自原版 [huami1314/WCLab](https://github.com/huami1314/WCLab)（App 最低 **iOS 16.0**）：
- **巨魔（`.tipa`）**：iOS 16.0 及以上（能安装 TrollStore 的系统均适用，沙盒自检显示 `direct: ok`）
- **侧载（`.ipa`）**：`hotd0g` 通道（默认，无需 App Group，需开启 iCloud Drive）与 `worse_query` 通道（自动兜底）

## 构建

需要 macOS、Xcode 与 `ldid`（可选 `XcodeGen`）：

```sh
.github/scripts/build-ipa.sh
```

会在 `build/` 生成 `WCLabPlus_<版本>.ipa` 与 `WCLabPlus_<版本>.tipa`。

## 鸣谢

- **[huami1314 — WCLab](https://github.com/huami1314/WCLab)**：本项目二改所基于的原版开源项目（GNU GPL v3）
- [huami1314 — WCABTestConfig](https://github.com/huami1314/WCABTestConfig)：远程实验清单规范与上游清单
- [lostfnm — hotd0g](https://github.com/lostfnm/hotd0g)：默认沙盒逃逸通道的原始研究（GPL-3.0）
- [rooootdev — blobswap](https://github.com/rooootdev/blobswap)：File Provider 书签引导方案（GPL-3.0）
- [forcequitOS / Taj C — worse_query](https://github.com/forcequitOS/worse_query)
- [PIE-xu — WCDuoGlass](https://github.com/PIE-xu/WCDuoGlass)

## Contributors

- **[talltze](https://github.com/talltze)** — 项目维护与需求设计
- **[Gemini](https://github.com/apps/gemini-code-assist)**（`gemini-code-assist[bot]`）— AI 协同开发与测试

## 免责声明

本项目仅供学习与技术交流。修改前请做好备份，修改微信实验缓存与动态配置可能导致微信功能异常，使用者须自行承担风险。

## 许可证

遵循上游原项目 [GNU GPL v3](LICENSE) 许可证开源 · Original Copyright © 2026 huamidev，Modifications © 2026 talltze & contributors。
