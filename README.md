# 小鱼日程 · xiaoyu_schedule

> **⚠️ 未开发完成**
>
> 这是一个用于作品展示的阶段性预览，目前只完成 W1–W2.5 的本地手动日程体验。
> W3 的 AI 解析与语音输入，以及 W4–W5、多端同步、Windows 端都尚未开始。
> 项目还没有做正式验收，请不要把它当作可以直接日常使用的成品。

产品愿景：**说一句话，AI 替你排好今天；卡片排成一条时间线，勾掉即完成。**  
目前 AI 还停留在 W3 的规划里，能跑通的是不依赖 AI 的本地手动闭环。

技术栈：Flutter 3.50.1 / Dart 3.14.0 · Riverpod · Drift（SQLite）· Android

## 项目进度

| 阶段 | 状态 | 说明 |
| --- | --- | --- |
| W1 骨架 | 已完成 | Flutter Android 工程、Drift 六张表及同步预留字段、浅 / 深色设计令牌、Banner、卡片流、现在时间线、空态 |
| W2 本地闭环 | 大部分完成 | 手动新建 / 编辑 / 完成 / 归档 / 恢复 / 撤销、左滑软删、回收站、冲突标黄、空态换一句、主题切换 |
| W2.5 交互改版 | 已完成（当前停留处） | 口语化时间、长按揭起并拖入置顶区、荧光笔高亮、撕走卷纸飞入归档、合成音效 |
| W3 AI + 语音 | 未开始 | 输入框与麦克风入口仍是占位；AiProvider、流式解析、确认与追问、ASR、规则降级、ai_jobs 均未接入 |
| W4 大屏与配置 | 未开始 | 日期预览、平板双栏、权限引导 |
| W5 打磨与验收 | 未开始 | 异常态、日志导出、CI 出包、真机内测 |
| Phase B 同步 / Phase C Windows | 未开始 | 仅预留数据结构（hlc / device_id / sort_key / op_log 等） |

完整产品设计与排期见 [总设计方案.md](总设计方案.md)。

## 现在已经能做什么

- **主页**：日期 Banner、天气占位、卡片时间线、当前时刻线、空态语句（可换一句）
- **便签卡片**：纸色 / 胶带 / 微倾斜 / 纸影，浅色与深色各一套视觉
- **置顶**：长按便签揭起 → 拖到顶部虚线「置顶」区；置顶便签带荧光笔高亮、整体略放大，长按可取消
- **完成归档**：打勾后便签卷成纸卷，飞入 Banner 的归档按钮；可撤销
- **归档页**：分为「已完成」和「回收站」两页；支持恢复、永久删除；左滑可软删进回收站
- **数据**：Drift / SQLite 六张表（events、op_log、settings、ai_jobs、weather_cache、quotes），写操作记 op_log，预留 sort_key / rev / device_id / hlc / deleted_at
- **设置**：跟随系统 / 浅色 / 深色三档主题，填充 100 条示例数据，清空本地数据
- **时间显示**：上午 6 点 / 下午 3 点半这样的口语化格式；时间冲突会在卡片上标黄

## 还没做 / 已知缺口

- W1–W2.5 之外的功能（见上表）都尚未开工：AI 解析、语音输入与确认/追问、日期预览、平板双栏、通知与权限引导、同步、Windows 端
- 编辑表单只能改当天的开始时间和时长；还不能选日期、不能编辑备注，也不支持拖拽改时间后的级联顺延
- 冲突检测只有「标黄」提示，不会自动重排或顺延
- 天气只是占位；提醒 / 通知没有实现
- 旧工作区的单元测试与 widget 测试没有随本次迁移带入，当前仓库**没有自动化测试**
- 迁移后已跑通 `flutter analyze`（0 issues），尚未在真机上重新走查，也没有随仓库提供 APK 产物

## 目录结构

```text
lib/
├─ app/          启动、主题、Provider、主题控制器
├─ core/         id 生成、时间格式化
├─ data/         Drift 建表与查询、Repository、种子数据
├─ domain/       纯函数规则（排序键、冲突检测）
├─ design/       通用组件：便签纸、便签飞行、置顶区、荧光笔文字、完成圆圈
├─ features/     home / editor / archive / settings
└─ services/     音效（合成 wav）
assets/audio/    撕胶带、笔尖划纸音效
android/         Android 工程壳（minSdk 26）
tool/            代码生成脚本、音效生成脚本
test/            （本次未迁移）
```

## 本地运行

环境：Flutter 3.50.1、Dart 3.14.0、Android SDK（本机为 android-36）；工程目前只包含 Android 平台。

```bash
flutter pub get
flutter run                 # 连接 Android 真机或模拟器
flutter build apk --debug
```

### 代码生成

改了 `lib/data/db/app_database.dart` 的表结构后，需要重新生成 `lib/data/db/app_database.g.dart`：

```powershell
.\tool\gen.ps1
```

中文路径下 Dart 的 AOT 写入会失败，脚本会借一个 ASCII 路径的目录联接（默认 `D:\dev\xy_build`）来跑 build_runner。
Android 侧已在 `android/gradle.properties` 打开 `android.overridePathCheck=true`，以支持中文工作区路径。

### 音效

`assets/audio/` 下的两个 wav 由 `tool/gen_audio.py` 用 numpy 合成；想换更好的音效，直接替换同名文件即可。

## 文档

- [总设计方案.md](总设计方案.md)：产品定位、交互、数据模型、技术选型与 W1–W5 排期
- 设计文档的部分交互章节仍按旧版「拖拽换位 / 级联顺延」描述，实际以 W2.5 的置顶交互和本 README 为准
