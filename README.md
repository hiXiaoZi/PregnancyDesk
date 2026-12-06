# 孕期工作台（PregnancyDesk）

给一位孕妈自己用的孕期工作台：打开一屏就能看清今天该做什么、下次产检还有几天、之前的报告单收在哪。

iOS 17+ / SwiftUI + SwiftData / 纯本地存储 / 无网络请求 / 无第三方 SDK。

需求来源：`孕期工作台App_需求文档_v1.0.md`（v1.0，2026-12-06）。
需求梳理与实现口径：`docs/需求梳理.md`。
验收对照表：`docs/验收清单.md`。

---

## 1. 环境要求

| 项 | 要求 |
| --- | --- |
| Xcode | 15.0 及以上（iOS 17 SDK） |
| Swift | 5.9 编译器，语言模式 5.0 |
| 部署目标 | iOS 17.0 |
| 设备 | iPhone，仅竖屏 |
| 依赖 | 无。仅使用系统框架：SwiftUI、SwiftData、Charts、WidgetKit、PhotosUI、LocalAuthentication、UserNotifications、ImageIO、PDFKit（渲染用 UIGraphicsPDFRenderer） |

## 2. 快速开始

### 方式一：直接打开生成的工程

```bash
open PregnancyDesk.xcodeproj
```

选择任意 iPhone 模拟器（iOS 17+）→ Run。

**没有 Mac？** 见第 10 节，用 GitHub Actions 在云端完成编译、截图与单元测试。

首屏会强制填写末次月经或预产期，填完才进入首页。

### 方式二：用 XcodeGen 重新生成工程

仓库同时提供 `Config/project.yml`，适合需要经常增删文件的场景：

```bash
brew install xcodegen
xcodegen generate --spec Config/project.yml --project .
open PregnancyDesk.xcodeproj
```

`PregnancyDesk.xcodeproj/project.pbxproj` 由 `scripts/generate_xcodeproj.py` 确定性生成，
两种方式产出的 target 与源文件清单一致。

### 真机运行前必改三处

| 位置 | 现值 | 需改为 |
| --- | --- | --- |
| App Bundle Identifier | `com.example.pregnancydesk` | 你自己的标识 |
| Widget Bundle Identifier | `com.example.pregnancydesk.widget` | 上者加 `.widget` |
| App Group | `group.com.example.pregnancydesk` | `group.<你的标识>`，App 与 Widget 两个 target 的 entitlements 同步修改 |

修改后还需在 Signing & Capabilities 中选择你的 Team，并为两个 target 都添加 App Groups 能力。

### 单元测试

```bash
xcodebuild test -project PregnancyDesk.xcodeproj -scheme PregnancyDesk \
  -destination 'platform=iOS Simulator,name=iPhone 15'
```

或在 Xcode 中 `Cmd+U`。测试覆盖孕周计算、日期互推、检查状态、喝水与预算计算、问候语选取、数字输入过滤。

## 3. 目录结构

```
PregnancyDesk/
├── PregnancyDesk.xcodeproj/          # 生成的工程（可直接打开）
├── PregnancyDesk/                    # App target
│   ├── App/                          # 入口、根容器、面容 ID 锁
│   ├── Common/                       # 设计令牌、文案、日期工具、组件、权限、通知、PDF
│   │   └── WidgetShared/             # App 与 Widget 共用（快照结构、孕周色阶）
│   ├── Models/                       # SwiftData 实体 + 纯逻辑（孕周、日期解析、状态、预算）
│   ├── Home/                         # 首页、问候区、五张卡片、头像、引导页
│   ├── Check/                        # 产检清单、检查详情
│   ├── Daily/                        # 每日打卡、项目管理、喝水总量
│   ├── Health/                       # 当日健康记录
│   ├── Report/                       # 报告单归档、全屏查看、导入、编辑、存储
│   ├── Shopping/                     # 购物分类详情、条目编辑
│   ├── Settings/                     # 设置、统计、紧急信息、导出 PDF、提醒
│   ├── Resources/
│   │   └── Assets.xcassets/          # AppIcon（1024×1024）与 AccentColor
│   └── Supporting/                   # Info.plist、entitlements
├── PregnancyDeskWidget/              # Widget Extension target
├── PregnancyDeskTests/               # 单元测试 target
├── Config/project.yml                # XcodeGen 规格
├── .github/workflows/ios-build.yml    # 无 Mac 时的云端构建流水线
├── scripts/
│   ├── generate_xcodeproj.py         # 生成 project.pbxproj
│   ├── make_appicon.py               # 生成 Assets.xcassets 与图标 PNG
│   └── validate_project.py           # 无 Xcode 环境下的结构校验
└── docs/                             # 需求梳理、验收清单
```

## 4. 架构要点

- **单一数据源**：`UserProfile` 只保留一条记录，承载日期、目标、提醒、紧急信息与安全开关；其余实体按天或按条目存储。
- **纯逻辑与 UI 分离**：孕周计算、日期互推、状态判定、预算归集、问候语选取都是无状态枚举/结构体，可脱离 UI 单测。
- **服务层**：`ReportService`（先落盘再建记录，存储不足不留半截数据）、`DailyService`（按天补齐任务、喝水 300ms 节流）、`NotificationScheduler`（按设置重建本地通知）、`WidgetSnapshotWriter`（写 App Group 快照并刷新时间线）。
- **设计令牌集中**：颜色、字号、间距、圆角、阴影全部在 `Common/DesignToken.swift`，深色模式通过动态色实现。
- **文案集中**：全部用户可见文案在 `Common/Strings.swift`，含 30 条问候语。
- **无网络**：全工程没有 `URLSession` 或任何 HTTP 调用；`scripts/validate_project.py` 会检查这一点。

## 5. 需求文档之外的实现口径

需求文档未覆盖但必须落地的细节，统一在这里说明（与 `docs/需求梳理.md` 第 6 节一致）：

1. **用工规范**：文档未提供代码风格/命名/注释/提交信息规则。本项目采用 Swift API Design Guidelines、类型 PascalCase、成员 camelCase、公共 API 文档注释、Conventional Commits（`feat/fix/test/docs/chore`）。
2. **标识**：Bundle ID 与 App Group 使用 `com.example.*` 占位，真机运行前需替换。
3. **头像**：文档要求 6 张内置插画但未给素材，这里用 6 款代码绘制的扁平线条头像（`AvatarIllustration`）替代。若要换成品牌插画，只需替换该视图。
4. **建议日期只读**：FR-03 写"必做清单可改日期"、FR-04 写"建议日期只读"，两者冲突。实现以 FR-04 为准：建议孕周/建议日期只读，实际日期可改。
5. **统计横轴**：FR-14 要求"体温、心情按天"同时"横轴为孕周"。实现把每日数据点画在"周 + 天/7"的小数孕周位置（如 12.43 周），两个要求同时满足。
6. **购物预算**：总预算为设置项（默认 ¥3000，可在设置页改）；本月已花 = 本月内标记已买的条目预算之和，跨月归零。
7. **报告单粒度**：1 张图 = 1 条记录，便于"批量导入后单张修改"；全屏查看在同一列表内左右滑动切换。
8. **下次产检文案**：数据模型无"上午/下午"字段，摘要显示 `下次产检 12月16日 周三`，不显示时段。
9. **相册写入权限**：FR-10"保存到相册"需要 `NSPhotoLibraryAddUsageDescription`（add-only），10.3 只列了读取权限。
10. **加做项孕周区间**：文档只给了 GBS 的 35–37 周，其余五项使用常规参考区间，可在 `CheckPlanCatalog.swift` 一处调整。
11. **每日任务定义表**：为支持"预置项可隐藏、自定义项可删"，拆出 `DailyTemplate` 保存定义，`DailyTask` 只存某天完成状态。
12. **打卡计数**：`3 / 6` 为"当日已完成 / 当日任务总数"，喝水算 1 项，运动与护理按启用条目计。
13. **面容 ID 时机**：冷启动必须解锁；后台停留超过 60 秒回前台重新解锁。
14. **图标素材**：文档未提供图标与强调色，这里用脚本生成品牌渐变 + 进度环的 1024×1024 图标，并配置 AccentColor；替换 `AppIcon.png` 即可换成正式视觉稿。

## 6. 已知限制

1. **本仓库在 Windows 环境生成，未经过 Xcode 实际编译**。已通过 `python scripts/validate_project.py` 校验工程结构（pbxproj 对象完整性、每个 Swift 文件归属、括号配平、文案引用、类型唯一性、模块导入完整性、资源目录、无网络代码），但首次在 macOS 打开时仍可能出现个别编译告警，需以 Xcode 的编译结果为准。
2. **图标为脚本生成的占位设计**：`Assets.xcassets` 已包含 1024×1024 的 AppIcon（品牌渐变 + 进度环，RGB 无 alpha）与 AccentColor，可直接构建出带图标的 App；若要换成正式视觉稿，替换 `AppIcon.appiconset/AppIcon.png` 即可，无需改工程配置。
3. **面容 ID 与小组件需真机或带小组件的模拟器验证**；模拟器需先 `Features → Face ID → Enrolled` 才能测试解锁。
4. **本地存储损坏时的兜底**：`ModelContainer` 创建失败会降级为内存容器（当次可用但不持久），不会崩溃，也不会静默删除用户数据。
5. **PDF 中文字体**依赖系统 PingFang，字号与换行按 A4 计算；极大图片会单独占一页。
6. **报告单超过 500 张**采用每次追加 60 条的增量加载，缩略图走 ImageIO 降采样与内存缓存。

## 7. 隐私与合规

- 无网络请求、无账号、无云同步、无埋点、无广告、无第三方 SDK。
- 权限仅在功能首次触发时申请：相册（选图/存图）、相机、通知、Face ID。
- 报告单原图存 `Documents/Reports/`，数据库只存文件名；头像存 `Documents/Avatars/`。
- 涉及身体数据与检查的页面底部固定 `本 App 仅作记录，不提供医疗建议，请以医生意见为准`；产检清单页顶部常驻 `时间为常规参考，请以医生安排为准`。
- 不做检查结果解读、不给用药建议、不做风险推断、不识别图片内容。

## 8. 提交信息规范

采用 Conventional Commits：

```
feat(home): 首页五卡与问候区
fix(daily): 喝水连点按 300ms 节流
test(models): 补充孕周与日期互推用例
docs(readme): 补充真机配置说明
chore(project): 重新生成 Xcode 工程
```

类型限定：`feat`、`fix`、`test`、`docs`、`chore`、`refactor`。作用域使用模块目录名（home/check/daily/health/report/shopping/settings/models/common/widget）。

## 9. 校验脚本

```bash
python scripts/make_appicon.py          # 生成 Assets.xcassets 与图标（可重复执行）
python scripts/generate_xcodeproj.py    # 重新生成工程
python scripts/validate_project.py      # 结构 + 源码静态校验
```

`validate_project.py` 检查项：pbxproj 括号与对象引用、每个 Swift 文件的 target 归属、非源码文件未混入 Sources、括号配平、`Strings.X.Y` 引用可解析、顶层类型不重复、无网络 API、**使用某框架 API 必 import 对应模块**、**资源目录与图标尺寸/透明度合规且挂在 Resources 阶段**。

图标由 `scripts/make_appicon.py` 纯 Python 生成（不依赖 Pillow），输出 1024×1024、颜色类型 2（RGB，无 alpha）的 PNG，符合 App Store 对图标的要求。

## 10. 没有 Mac 时如何构建

**先说限制**：`.ipa` / `.app` 必须由 macOS 上的 Xcode 工具链产出，并且装到真机需要 Apple 签名。Windows 上无法生成安装包，只能改代码。以下三条路径都不需要你拥有 Mac。

### 路径 A：GitHub Actions（推荐，免费）

仓库已内置 `.github/workflows/ios-build.yml`，推送后在 GitHub 提供的 macOS 运行器上自动执行：静态校验 → 编译 → 启动模拟器截图 → 单元测试 → 上传产物。

```bash
cd PregnancyDesk
git remote add origin https://github.com/<你的账号>/<仓库名>.git
git branch -M main
git push -u origin main
```

推送完成后，仓库页 → **Actions** → 左侧 `iOS Build & Test` → 选一次运行 → 在页面底部 **Artifacts** 下载 `ios-build-<编号>`，内含：

| 产物 | 说明 |
| --- | --- |
| `screenshots/01-onboarding.png` | App 真实运行的界面截图，用来核对视觉 |
| `screenshots/PregnancyDesk-simulator.zip` | 未签名的模拟器版 `.app` |
| `build/TestResults.xcresult` | 单元测试结果（可在 Xcode 中打开查看每条用例） |
| `xcodebuild-build.log` / `xcodebuild-test.log` | 编译与测试完整日志，出错时把关键行发我 |

也可以在 Actions 页面点 **Run workflow** 手动触发。

**构建失败时怎么排查**：流水线会在失败时把编译错误、日志尾部、`xcodebuild -list` 与可用模拟器清单写入仓库的 `ci-logs` 分支（文件 `ci/last-failure.md`），地址：

```
https://raw.githubusercontent.com/<账号>/<仓库名>/ci-logs/ci/last-failure.md
```

该分支不参与构建，也不会污染 `main`。默认分支上的 `ci/` 目录被 `.gitignore` 排除。

### 路径 B：Codemagic（也能直接出 ipa）

到 codemagic.io 用 GitHub 账号登录，添加该仓库，选 `iOS` 工作流，构建命令填：

```bash
python3 scripts/make_appicon.py && python3 scripts/generate_xcodeproj.py
xcodebuild -project PregnancyDesk.xcodeproj -scheme PregnancyDesk \
  -configuration Release -sdk iphoneos -archivePath build/App.xcarchive archive
```

它提供免费额度，并可在网页上上传签名证书与描述文件，直接产出可安装的 `.ipa`。

### 路径 C：按小时租一台云 Mac

MacinCloud、MacStadium 等按小时计费（约 $1/小时起），远程桌面进去就是完整 Xcode，可直接用 Xcode 打开 `PregnancyDesk.xcodeproj` 运行与调试，也可以连真机。

### 不上架 App Store，怎么装到自己手机上

三条路，都不经过 App Store 审核：

| 方式 | 费用 | 有效期 | 需要什么 | 小组件 |
| --- | --- | --- | --- | --- |
| 免费 Apple ID 自签名（Sideloadly / AltStore） | 0 | 7 天，到期重签 | 一台 Windows 即可 | ✗ App Groups 不被免费证书支持 |
| 付费开发者 Ad Hoc 分发 | $99/年 | 1 年 | 登记设备 UDID | ✓ |
| TestFlight 内测 | $99/年 | 每个版本 90 天 | 仅需 beta 审核，不上商店 | ✓ |

#### Windows 上完成自签名安装（无需 Mac）

1. 从 Actions 产物下载 `PregnancyDesk-unsigned.ipa`。
2. 安装 [Sideloadly](https://sideloadly.io)（iOS 设备连接还需安装 iTunes 或 Apple 设备驱动）。
3. iPhone 用数据线连接电脑，在手机上点「信任此电脑」。
4. 打开 Sideloadly，把 ipa 拖进去，`Apple ID` 填自己的账号，点 Start。
   - 开了双重认证的账号，通常需要在 appleid.apple.com 生成一个 **App 专用密码** 填进去。
   - 若提示 Bundle ID 冲突，勾选 `Change Bundle ID` 再签一次。
5. 手机上：设置 → 通用 → VPN 与设备管理 → 信任你的开发者证书，然后就能打开 App。
6. **7 天后过期**：重复第 4 步即可，同一 Bundle ID 覆盖安装，本地数据保留。想免手动续签，用 AltStore + AltServer，在同一 Wi-Fi 下自动刷新。

免费证书的已知限制：不支持 App Groups。App 与小组件因此无法共享数据，小组件会显示「暂未同步 / 打开 App 后这里会显示孕周与打卡」，**不会显示任何孕周数字**（避免给出错误信息）。App 主体（首页、产检、每日、健康、报告、购物、设置、PDF 导出）不受影响。免费账号同时最多自签 3 个 App。

首次安装后尚未打开过 App 时，小组件同样显示该提示；打开一次 App 写完快照即恢复。

#### 持续签名（7 天到期怎么办）

7 天有效是免费证书的硬限制，工具能做的只是「到期前替你重签」。四种选择，按省心程度排序：

| 方案 | 一次性准备 | 每 7 天要做的事 | 电脑需要常开 | 适用 |
| --- | --- | --- | --- | --- |
| **付费开发者账号 + Ad Hoc** | 注册 $99/年、登记 UDID | 无（证书 1 年） | 否 | 长期自用，最省心 |
| **SideStore**（AltStore 分支） | 约 30 分钟，需生成 pairing file | 无感，手机端自动刷新 | 否 | 不想开电脑 |
| **AltStore + AltServer** | 约 20 分钟，装 iTunes + AltServer | 无感，靠 AltServer 刷新 | 是（同 Wi-Fi） | 家里有常开的 PC |
| **Sideloadly 手动重签** | 约 10 分钟 | 插线点一次，约 2 分钟 | 否 | 偶尔用、不想折腾 |

`Sideloadly` 手动路线最简单：到期后重复「拖 ipa → 点 Start」，同一 Bundle ID 覆盖安装，本地数据保留。

`AltStore` 自动路线：Windows 装非商店版 iTunes 与 iCloud（提供驱动）、装 AltServer，手机同 Wi-Fi 连接后 AltServer 负责续签；电脑关机或不在同一网络时不会续签。

`SideStore` 自动路线：用 pairing file 让手机自己作为刷新主机，配 `LocalDevVPN` 在后台运行，无需电脑常驻；首次配对步骤比 AltStore 多一步。

若打算长期使用，**付费账号（$99/年）比省下的 52 次重签更划算**，且能启用 App Groups 让小组件正常工作。

产物的保留期已设为 90 天，续签时可直接复用同一份 `PregnancyDesk-unsigned.ipa`，不必重新构建。

#### 想要小组件也正常

需使用付费开发者账号（$99/年），改用 Ad Hoc：在开发者后台登记设备 UDID，为 App 与 Widget 两个 target 配置 `group.com.example.pregnancydesk` 对应的 App Group，`xcodebuild -exportArchive` 导出已签名 ipa 后用 Apple Configurator 或直接安装。

免费签名与证书配置属于账号侧操作，需要你本人登录 Apple 账号，这一步无法由代码完成。
