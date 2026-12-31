[English](./README.md)

# Hello-SUD-OpenPaaS-iOS

本工程同时提供两套彼此独立的 iOS 游戏接入示例：

- **OP（OpenPaaS）**：通过 `SUDOP` 获取平台游戏列表、完成用户鉴权并启动游戏。
- **GI（Game Interaction）**：通过 `SUDGI` 按 `gameId + roomId` 加载互动小游戏，并处理 App 与游戏之间的状态交互。

两套流程共用同一 `SUDGI` SDK 二进制，但在宿主层分别通过 `SUDOPWrappedClientKit` 与 `SUDGIWrapper` 封装各自能力，并使用不同的入口页面、配置参数、鉴权凭证和生命周期 API。接入业务工程前请先确认目标方案，不要混用 OP 的 `userSignature` 与 GI 的短期 `code`。

## OP 与 GI 的区别

| 对比项 | OP（OpenPaaS） | GI（Game Interaction） |
| --- | --- | --- |
| SDK 入口 | `<SUDGI/SUDOP.h>`（`SUDOP`） | `<SUDGI/SUDGI.h>`（`SUDGI`） |
| Demo 入口 | `OPListViewController` | `GIQuickStartViewController` |
| 游戏列表 | `[SUDOP getGameListWithSelectionId:options:completion:]` 分页获取 | `GIGameRepository` 本地演示列表 |
| 用户凭证 | 业务服务端生成 `userSignature` | 业务服务端签发短期 `code` |
| 启动参数 | `gameId`、语言 | `gameId`、`roomId`、语言、`code` |
| 启动 API | `[SUDOP startGame:language:...]` | `[SUDGI loadMG:fsmMG:]` |
| 生命周期 | `start / play / pause / stop / destroy` | `playMG / pauseMG / destroyMG` |
| 宿主桥接 | `SUDOPWrappedClientDelegate`（`SUDOPWrappedClientKit`） | `SudFSTAPPDecorator` 与 `SudFSMMGDecorator`（`SUDGIWrapper`） |

## 环境要求

- iOS 15.0 及以上
- Xcode（含 iOS SDK）
- CocoaPods（用于示例工程与本地 Pod 依赖）

示例工程默认依赖的 SDK 版本定义在 `project/Example/QuickStart/Podfile`，当前为 `SUDGI ~> 3.3.0`。

## 快速运行 Demo

在仓库根目录执行：

```shell
cd project/Example/QuickStart
pod install --repo-update
open QuickStart.xcworkspace
```

1. 务必打开生成的 `QuickStart.xcworkspace`，不要直接打开 `.xcodeproj`。
2. 选择 `QuickStart` Scheme 和 iOS 15.0+ 模拟器或真机。真机运行前请在 Xcode 中配置自己的开发团队（Development Team）与签名。
3. 启动后在首页分别点击 **语言设置**、**OpenPaaS 游戏** 或 **GI 游戏** 进行体验。

命令行构建与运行单元测试：

```shell
cd project/Example/QuickStart
xcodebuild test \
  -workspace QuickStart.xcworkspace \
  -scheme QuickStart \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO
```

## 工程结构

```text
project/
├── Example/QuickStart/
│   ├── Podfile                                   # SDK 与本地 Pod 依赖声明
│   ├── QuickStart.xcworkspace                    # Xcode 工作空间
│   ├── QuickStart/
│   │   ├── AppDelegate.m / SceneDelegate.m       # 窗口初始化与语言恢复
│   │   ├── ViewController.m                      # 首页（版本信息、语言/OP/GI 入口）
│   │   ├── Common/
│   │   │   ├── SUDDemoAppConfig.{h,m}            # OP 与 GI 演示配置
│   │   │   ├── SUDDemoLanguageManager.{h,m}      # 运行时多语言切换与标签规范化
│   │   │   └── SUDNavigationController.{h,m}     # 屏幕方向与状态栏代理
│   │   ├── Main/
│   │   │   └── SUDLanguageSettingsViewController.{h,m} # 语言设置页
│   │   ├── OP/                                   # OP 完整流程
│   │   │   ├── Data/                             # OPSession 与本地存储
│   │   │   ├── Net/                              # 登录与 userSignature 请求
│   │   │   ├── Repository/                       # 游戏列表分页、去重与取消
│   │   │   └── UI/                               # OPListViewController / OPGameViewController / OPPresentation
│   │   ├── ClientHandler/
│   │   │   └── DemoWrappedClientHandler.{h,m}    # OP 宿主能力桥接
│   │   ├── Game/                                 # OP 胶囊控件、游戏信息弹窗与详情页
│   │   ├── GI/                                   # GI 完整流程
│   │   │   ├── Data/                             # GIGameModel / GIGameRepository
│   │   │   ├── GIGameEventHandler.{h,m}          # getCode、安全区与状态交互示例
│   │   │   ├── UI/                               # GIQuickStartViewController / GIGameRoomViewController
│   │   │   └── Widget/                           # 房间顶栏、底栏、选游戏与更多弹窗
│   │   ├── Assets.xcassets/                      # 图片与图标资源
│   │   └── *.lproj/Localizable.strings           # 7 种语言本地化文案
│   └── QuickStartTests/                          # OP 与多语言核心逻辑单元测试
├── SUDOPWrappedClientKit/                        # OP 宿主默认 UI/媒体/权限封装 Pod
└── SUDGIWrapper/                                 # GI 状态机装饰器与生命周期辅助 Pod
```

应用首页为 `ViewController`，首页只负责路由跳转，OP 与 GI 的业务代码彼此隔离、互不调用。

## 安装 SDK 与公共封装模块

### CocoaPods（推荐，与 Demo 一致）

SUD SDK 的 Podspec 发布在 SUD 公开 Specs 源，第三方依赖继续由 CocoaPods CDN 提供。在宿主工程的 `Podfile` 中添加：

```ruby
source 'https://github.com/SUD-GLOBAL/Specs.git'
source 'https://cdn.cocoapods.org/'

platform :ios, '15.0'
use_frameworks!

sdk_version = '3.3.0'

target 'YourAppTarget' do
  pod 'SUDGI', "~> #{sdk_version}"

  # 可选：按实际业务启用广告适配器
  # pod 'SUDM/admob', "~> #{sdk_version}"

  # OP 宿主默认封装（按需引入）
  pod 'SUDOPWrappedClientKit', :path => '../../SUDOPWrappedClientKit/'

  # GI 状态机与生命周期封装（按需引入）
  pod 'SUDGIWrapper', :path => '../../SUDGIWrapper/'
end
```

说明：

- `SUDGI` 会自动引入 `SUDCoreKit` 和 `SUDReport`，无需单独声明。
- `SUDOPWrappedClientKit` 提供 OP 游戏所需的默认 Toast、Modal、ActionSheet、图片选择/预览/保存、视频播放及系统权限引导封装。
- `SUDGIWrapper` 提供 GI 所需的 `SudGameManager`、`SudGameBaseEventHandler`、`SudFSTAPPDecorator`、`SudFSMMGDecorator` 及状态模型。
- 如需接入 AdMob 广告，启用 `pod 'SUDM/admob', '~> 3.3.0'`，并在宿主 `Info.plist` 中配置 `GADApplicationIdentifier` 与对应的 `SKAdNetworkItems`。不需要广告时请勿引入冗余广告依赖。
- 需要调试本地 SDK 时，先将 SDK 产物放入 `project/SUDSDK/`，取消 `Podfile` 中本地 SDK 依赖的注释，同时注释对应的远程 SDK 依赖，再执行 `pod install`。同一 SDK 的本地和远程声明不要同时启用。

执行安装：

```shell
pod install --repo-update
```

### Swift Package Manager（仅 SDK / OP 包装层）

也可在 Xcode 中通过 **File > Add Package Dependencies…** 添加以下依赖：

| Package URL | 版本规则 | Product |
| --- | --- | --- |
| `https://github.com/SUD-GLOBAL/sud-gi-ios.git` | Exact Version `3.3.0` | `SUDOPWrappedClientKit` |
| `https://github.com/SUD-GLOBAL/sud-gi-ios.git` | Exact Version `3.3.0` | `SUDGI` |
| `https://github.com/SUD-GLOBAL/sud-m-ios.git` | Exact Version `3.3.0` | `SUDM-admob` |

- 仅需在同一个 Target 中选择一种安装方式（CocoaPods 或 SwiftPM），不要重复引入。
- 若启用 `SUDM-admob`，请在 **Other Linker Flags** 中保留 `$(inherited)` 并添加 `-ObjC`。

### 头文件引入

Objective-C：

```objc
#import <SUDGI/SUDOP.h>
#import <SUDGI/SUDGI.h>
#import <SUDOPWrappedClientKit/SUDOPWCKDefaultWrappedClient.h>
#import <SUDGIWrapper/SUDGIWrapper.h>
```

Swift：

```swift
import SUDGI
import SUDOPWrappedClientKit
```

# OP（OpenPaaS）接入

## 1. 适用场景

OP 示例覆盖以下完整流程：

- 从 OpenPaaS 获取当前应用或指定选品下的游戏列表；
- 使用业务自己的账号体系登录；
- 从业务服务端获取 `userSignature`；
- 调用 `[SUDOP initializeWithConfiguration:completion:]` 初始化 SDK；
- 调用 `[SUDOP authWithUserSignature:completion:]` 同步用户登录态；
- 调用 `[SUDOP startGame:language:...]` 启动指定游戏。

## 2. 关键代码

```text
project/Example/QuickStart/QuickStart/
├── OP/
│   ├── Data/
│   │   ├── OPSession.{h,m}                       # 本地会话模型与有效期校验
│   │   └── OPSessionStore.{h,m}                  # NSUserDefaults 会话与 Idempotency-Key 持久化
│   ├── Net/
│   │   └── OPApiClient.{h,m}                     # /api/auth/login 与 /api/openpaas/user-signature
│   ├── Repository/
│   │   └── OPRepository.{h,m}                    # 游戏列表分页、按 gameId 去重与取消保护
│   └── UI/
│       ├── OPPresentation.{h,m}                  # 游戏名称/图标多语言字段回退
│       ├── OPListViewController.{h,m}            # SDK 初始化、3 列游戏列表、空态与重试
│       └── OPGameViewController.{h,m}            # 游戏容器、加载、横竖屏、胶囊与生命周期
├── ClientHandler/
│   └── DemoWrappedClientHandler.{h,m}            # 继承 SUDOPWCKDefaultWrappedClient 的业务回调
└── Game/
    ├── SUDDemoCapsuleView.{h,m}                  # 右上角胶囊控件（更多/关闭）
    ├── SUDOPDemoGameInfoSheetView.{h,m}          # 胶囊“更多”底部弹窗（重新进入/游戏信息）
    └── SUDDemoGameInfoViewController.{h,m}       # 游戏详情页
```

## 3. 配置 OP 参数

在 `project/Example/QuickStart/QuickStart/Common/SUDDemoAppConfig.m` 中替换演示参数：

```objc
+ (NSString *)opAppId {
    return @"YOUR_OP_APP_ID";
}

+ (NSString *)opAppKey {
    return @"YOUR_OP_APP_KEY";
}

+ (NSString *)opSelectionId {
    return @"YOUR_SELECTION_ID";
}

+ (NSString *)opAppBaseURL {
    return @"https://your-app-server.example.com";
}
```

- `opAppId`、`opAppKey`：用于初始化 `SUDOP`，必须与控制台中登记的 iOS 应用一致。
- `opSelectionId`：选品 ID；为空字符串时调用不带选品 ID 的 `[SUDOP getGameListWithOptions:completion:]`。
- `opAppBaseURL`：接入方自己的业务服务端地址。
- 正式上线前必须替换 Demo 参数，并在控制台登记正式的 Bundle Identifier（`PRODUCT_BUNDLE_IDENTIFIER`）。

## 4. 对接业务服务端

`OPApiClient` 演示两个业务接口：

```text
POST /api/auth/login
POST /api/openpaas/user-signature
```

`/api/auth/login` 是 App 自己的游客登录接口。请求体携带当前配置的 OpenPaaS `appId`，并通过 `Idempotency-Key` 避免重复创建游客用户。客户端保存服务端返回的 App Token、有效期与用户资料；本地会话失效时重新登录。

请求：

```http
POST /api/auth/login HTTP/1.1
Content-Type: application/json
Idempotency-Key: <8～200 个字符的稳定随机键>

{
  "appId": "YOUR_OP_APP_ID"
}
```

成功返回（`200 OK`，`appTokenExpiresIn` 单位为秒）：

```json
{
  "appToken": "<不透明的 App Token>",
  "appTokenExpiresIn": 2592000,
  "uid": 10000,
  "nickname": "小星星",
  "avatarUrl": "https://cdn.example.com/avatars/10000/avatar.png",
  "casdoorBound": false
}
```

`/api/openpaas/user-signature` 用于获取 OP SDK 鉴权所需的 `userSignature`。请求携带 `Authorization: Bearer <App Token>`，并校验返回的 `appId`、用户 ID 与当前会话一致。收到 HTTP 401 时，Demo 会清理本地会话、重新匿名登录并重试一次。

请求：

```http
POST /api/openpaas/user-signature HTTP/1.1
Authorization: Bearer <不透明的 App Token>
Content-Type: application/json

{}
```

成功返回（`200 OK`，`expiresAt` 为 ISO 8601 时间）：

```json
{
  "appId": "YOUR_OP_APP_ID",
  "user": {
    "id": 10000,
    "name": "小星星",
    "avatar": "https://cdn.example.com/avatars/10000/avatar.png"
  },
  "userSignature": "<短期 userSignature>",
  "expiresAt": "2026-10-15T12:00:00.000Z"
}
```

两个接口的非 2xx 响应使用统一错误结构：

```json
{
  "error": {
    "code": "APP_TOKEN_INVALID_OR_EXPIRED",
    "message": "App Token 无效或已过期",
    "requestId": "<请求 ID>"
  }
}
```

生产环境必须遵守以下安全边界：

- `userSignature` 由业务服务端生成，iOS 客户端只负责请求和透传；
- 数据加密密钥、应用私钥、App Secret 等服务端密钥严禁打包进 IPA；
- 不通过 URL Scheme、Universal Link、日志或埋点泄露 App Token、`userSignature` 或服务端密钥；
- `userSignature` 应设置合理有效期，过期后向业务服务端重新申请。

## 5. 页面权限、屏幕方向与容器准备

在宿主应用的 `Info.plist` / Build Settings 中确认：

- 按业务需要配置隐私权限说明（如 `NSCameraUsageDescription`、`NSPhotoLibraryUsageDescription`、`NSMicrophoneUsageDescription`）；
- 支持横竖屏方向（`UIInterfaceOrientationPortrait`、`UIInterfaceOrientationLandscapeLeft`、`UIInterfaceOrientationLandscapeRight`），并在根 `UINavigationController`（参考 `SUDNavigationController`）中将 `supportedInterfaceOrientations` 与 `shouldAutorotate` 代理给当前栈顶页面；
- 游戏页面提供全屏可见的 `UIView` 作为游戏挂载容器，不要将其隐藏（`hidden = YES`）或设置为零尺寸。

## 6. 打开 OP 游戏列表

```objc
OPListViewController *vc = [[OPListViewController alloc] init];
[self.navigationController pushViewController:vc animated:YES];
```

完整链路：

```text
SUDOP initializeWithConfiguration:completion:
  -> OPRepository 分页调用 getGameListWithSelectionId:options:completion:
  -> 按 gameId 去重并渲染 3 列网格列表
  -> 用户点击游戏卡片
  -> 推入 OPGameViewController（传入 gameId 与 gameName）
```

列表分页从第 `0` 页开始，每页 `20` 条。实现处理了空页、页码不前进、重复 `gameId`、最大页数上限以及退出页面时的请求取消与过期回调丢弃。

## 7. 启动游戏与宿主能力桥接

`OPGameViewController` 内部按以下顺序启动游戏：

```text
确保 SUDOP initializeWithConfiguration 已完成
  -> 检查当前 SDK 周期内是否已通过 SUDOP authWithUserSignature 鉴权
  -> 未鉴权时恢复有效本地会话（或请求 /api/auth/login），拉取最新 userSignature 并调用 authWithUserSignature
  -> 调用 SUDOP startGame:language:didGameViewCreated:didGameHandleCreated:progress:completion:
  -> didGameViewCreated：在主线程将游戏 View 铺满挂载到 gameContainerView，并保持右上角胶囊在最前
  -> didGameHandleCreated：保存 gameHandle，绑定权限/退出/状态监听，注册 DemoWrappedClientHandler，并按 gameInfo.deviceOrientation 切换横竖屏
```

说明：

- `SUDOP authWithUserSignature:` 成功一次后，同一 SDK 周期内再次启动其他游戏可跳过重复鉴权；同时需注册 `[SUDOP setAuthInvalidatedListener:]`，收到登录态失效通知后重置标记并在下次启动重新获取签名。
- 不要缓存并复用过期的 `userSignature`。
- `DemoWrappedClientHandler` 继承 `SUDOPWCKDefaultWrappedClient`：
  - `onGetLegacyUserIdentity:` 与 `onGetUserInfo:` 返回当前会话用户标识与资料；
  - `getMenuButtonBoundingClientRect` 返回右上角胶囊在页面中的位置矩形，避免游戏 UI 与胶囊重叠；
  - `getAppBaseInfo` 返回宿主 App 版本号；
  - 其余弹窗、图片、视频、权限能力由 `SUDOPWCKDefaultWrappedClient` 默认承接。正式接入时按业务需要补齐支付、用户资料等回调。

## 8. 生命周期与退出

`OPGameViewController` 监听应用前后台通知，并映射到 `id<SUDRTGameHandle>`：

- `UIApplicationWillEnterForegroundNotification` -> `[gameHandle start:nil]`（状态为 `WAITING` 时）
- `UIApplicationDidBecomeActiveNotification` -> `[gameHandle play]`（状态为 `RUNNING` 时）
- `UIApplicationWillResignActiveNotification` -> `[gameHandle pause]`（状态为 `PLAYING` 时）
- `UIApplicationDidEnterBackgroundNotification` -> `[gameHandle stop:nil]`（状态为 `RUNNING` 时）

在点击胶囊关闭、收到游戏退出回调（`onQueryExit:result:`）、页面 `viewWillDisappear` 出栈或 `dealloc` 时，必须执行清理：

1. 取消未完成的网络请求（`[apiClient cancelAll]`）；
2. 销毁加载任务与游戏句柄（`[gameTask destroy]`、`[gameHandle destroy]`）；
3. 移除游戏 View，并将页面屏幕方向恢复为竖屏。

## 9. 迁移 OP 到业务 App

至少迁移并适配以下内容：

1. `QuickStart/OP/` 全部业务代码；
2. `QuickStart/ClientHandler/DemoWrappedClientHandler.{h,m}` 与 `QuickStart/Game/` 中的胶囊及游戏信息组件；
3. 本地 Pod `project/SUDOPWrappedClientKit`（或通过 SwiftPM 引入对应产品）；
4. OP 图标占位资源与多语言文案；
5. `SUDDemoAppConfig` 中的 OP 应用参数与业务服务端地址；
6. 业务自己的登录态管理、`userSignature` 接口，以及 `DemoWrappedClientHandler` 中的支付/用户资料等真实业务实现；
7. 屏幕方向代理与隐私权限配置。

# GI（Game Interaction）接入

## 1. 适用场景

GI 示例适合互动小游戏房间场景：业务方已确定 `gameId`，为玩家分配房间号 `roomId`，从业务服务端获取短期 `code`，再通过 `[SUDGI loadMG:fsmMG:]` 加载游戏。同一款游戏中的玩家使用相同 `roomId` 即可进入同一个房间。

GI 与 OP 不共用账号会话。当前 Demo 在单次进程内随机生成一个演示 `userId`（`[GIGameEventHandler demoUserId]`）；正式接入必须替换为业务账号体系中稳定且唯一的用户 ID。

## 2. 关键代码

```text
project/Example/QuickStart/QuickStart/GI/
├── Data/
│   ├── GIGameModel.{h,m}                         # GI 游戏数据模型
│   └── GIGameRepository.{h,m}                    # 26 款本地演示游戏清单
├── GIGameEventHandler.{h,m}                      # 继承 SudGameBaseEventHandler：getCode、安全区与状态回调
├── UI/
│   ├── GIQuickStartViewController.{h,m}          # GI 大厅：房号输入与 3 列游戏选择
│   └── GIGameRoomViewController.{h,m}            # 游戏房间：容器、顶栏/底栏、切游戏与生命周期
└── Widget/
    ├── GIGameRoomTopView.{h,m}                   # 房间顶栏（房名、房号、选择游戏、更多）
    ├── GIGameRoomBottomView.{h,m}                # 房间底栏演示 UI
    ├── GIGameModeSheetView.{h,m}                 # 选择游戏 / 关闭游戏底部弹窗
    └── GIGameRoomMoreSheetView.{h,m}             # 顶部“更多 / 退出房间”面板
```

## 3. 配置 GI 参数

在 `project/Example/QuickStart/QuickStart/Common/SUDDemoAppConfig.m` 中配置：

```objc
+ (NSString *)giAppId {
    return @"YOUR_GI_APP_ID";
}

+ (NSString *)giAppKey {
    return @"YOUR_GI_APP_KEY";
}

+ (NSString *)giLoginURL {
    return @"https://your-app-server.example.com/login";
}

+ (BOOL)giGameIsTestEnv {
    return YES;
}

+ (NSString *)giDefaultRoomId {
    return @"10000";
}
```

- `giAppId`、`giAppKey`：SUD 平台为当前应用分配的 GI 参数。
- `giLoginURL`：业务服务端签发短期 `code` 的接口地址。
- `giGameIsTestEnv`：测试环境传 `YES`，正式环境传 `NO`，需与后台配置保持一致。
- `giDefaultRoomId`：仅用于 Demo；生产环境应由业务房间服务下发。
- 应用的 Bundle Identifier 必须在 SUD 控制台完成登记。

## 4. 对接 GI 登录接口

`GIGameEventHandler` 的 `onGetCode:success:fail:` 向 `giLoginURL` 发送 `POST` 请求：

```json
{
  "user_id": "业务用户 ID",
  "app_id": "GI App ID"
}
```

并解析返回：

```json
{
  "ret_code": 0,
  "data": {
    "code": "服务端签发的短期 code"
  }
}
```

正式接入时请替换为业务自己的网络层，并遵守：

- 每次 SDK 请求 `code` 时均向业务服务端拉取最新值，不缓存短期 `code`；
- `appSecret` 与签名逻辑仅保留在服务端；
- 页面退出或切换游戏时调用 `cancelPendingRequests` 取消未完成请求，忽略过期异步回调；
- SDK 回调 `onExpireCode:dataJson:` 时重新获取 `code`，调用 `[self.sudFSTAPPDecorator updateCode:code]` 并向 `handle` 回传结果（`SudGameBaseEventHandler` 已默认封装）。

## 5. 容器与安全区准备

在房间页中准备一个全屏可见的 `UIView` 容器（`gameContainerView`）：

- 容器不可设置为 `hidden = YES`，且需在完成布局（拥有非零 `bounds`）后再触发首次加载；
- 宿主顶栏、底栏等业务 UI 可覆盖在 `gameContainerView` 上方，同时在 `GIGameEventHandler` 中覆写 `onGetGameViewInfo` 返回匹配的安全操作区（以 pt 单位设置，`SudGameBaseEventHandler` 内部会自动乘以 `UIScreen.mainScreen.nativeScale` 换算为 px）：

```objc
- (nonnull GameViewInfoModel *)onGetGameViewInfo {
    GameViewInfoModel *m = [super onGetGameViewInfo];
    UIEdgeInsets safeArea = [self currentSafeAreaInsets];
    CGFloat statusBarHeight = safeArea.top > 0 ? safeArea.top : 20.0;
    m.view_game_rect.left = 0;
    m.view_game_rect.top = (NSInteger)(statusBarHeight + 44.0);
    m.view_game_rect.right = 0;
    m.view_game_rect.bottom = (NSInteger)(safeArea.bottom + 54.0);
    return m;
}
```

## 6. 打开 GI 页面并加载游戏

打开 Demo 游戏大厅：

```objc
GIQuickStartViewController *vc = [[GIQuickStartViewController alloc] init];
[self.navigationController pushViewController:vc animated:YES];
```

业务已持有 `roomId` 和 `gameId` 时可直接进入房间：

```objc
GIGameRoomViewController *vc = [[GIGameRoomViewController alloc] initWithRoomId:roomId gameId:gameId];
[self.navigationController pushViewController:vc animated:YES];
```

加载链路（由 `SudGameManager` 编排）：

```text
校验参数并销毁上一个游戏（递增 loadGeneration，取消旧请求）
  -> 调用 GIGameEventHandler onGetCode:success:fail: 获取短期 code
  -> [SUDGI initSDK:paramModel listener:]
  -> [SUDGI loadMG:paramModel fsmMG:sudFSMMGDecorator]（游戏 View 自动挂载到 paramModel.gameViewContainer）
  -> 将返回的 id<ISUDFSTAPP> 绑定到 sudFSTAPPDecorator
```

`gameId <= 0` 表示关闭当前游戏。`SudGameManager` 内置 `loadGeneration` 代次校验，防止退出房间或快速切换游戏时旧回调误加载已销毁的游戏。

## 7. 游戏列表与房间

`GIGameRepository` 为静态演示数据，不会从平台动态同步。迁移时可以：

- 用业务自己的后台游戏列表替换 `GIGameRepository`；
- 保留 `GIGameModel`，由业务接口填充 `gameId`、名称与图标；
- 跳过选择页，直接推入 `GIGameRoomViewController`。

`roomId` 由接入方定义，应在房间生命周期内保持稳定且可追踪，不要使用昵称等易变或敏感字段。

## 8. 生命周期、游戏配置与状态交互

在加载游戏前通过 `GIGameEventHandler` 配置游戏选项：

```objc
- (nonnull GameCfgModel *)onGetGameCfg {
    GameCfgModel *cfg = [GameCfgModel defaultCfgModel];
    cfg.ui.ping.hide = NO;
    return cfg;
}
```

生命周期管理：

- `viewWillAppear:` 调用 `[self.gameEventHandler.sudFSTAPPDecorator playMG]`；
- `viewWillDisappear:` 调用 `[self.gameEventHandler.sudFSTAPPDecorator pauseMG]`；
- `SudFSTAPPDecorator` 默认同时监听 `UIApplicationDidBecomeActiveNotification` / `UIApplicationWillResignActiveNotification` 以维护前后台状态；
- 点击「退出房间」、页面出栈与 `dealloc` 时必须调用 `cancelPendingRequests` 与 `[self.gameManager destroyGame]`。

状态交互：

- **App -> 游戏**：通过 `SudFSTAPPDecorator` 发送（如 `notifyAppComonSelfInV2:seatIndex:isSeatRandom:teamId:`）；
- **游戏 -> App**：在 `GIGameEventHandler` 中实现 `SudFSMMGListener` 对应回调（如 `onGameMGCommonGameState:model:`）。
- 发送涉及网络的状态后不要立即销毁页面或游戏，需按对应状态文档等待回调或预留发送时间。

## 9. 迁移 GI 到业务 App

至少迁移并适配以下内容：

1. `QuickStart/GI/` 下需要的页面、事件处理器、模型与自定义控件；
2. 本地 Pod `project/SUDGIWrapper`；
3. GI 游戏图标、房间背景与多语言文案；
4. 业务自己的用户 ID、房间 ID、游戏列表与短期 `code` 接口；
5. 安全操作区、游戏语言、游戏 UI 配置与状态交互逻辑；
6. 真机进房、切后台恢复、切游戏、退出及弱网/异常恢复验证。

# OP 与 GI 共存注意事项

- 两套配置独立维护（`op*` 与 `gi*`），不要交叉引用。
- OP 使用 `userSignature`；GI 使用短期 `code`，二者不可混用。
- OP 游戏列表来自 `SUDOP` 平台接口；GI Demo 列表来自本地静态数据。
- 两套页面各自持有并销毁游戏实例，不要用同一个全局单例同时管理两者。
- 首页语言设置会即时更新 Demo 与 `SUDOPWrappedClientKit` 的默认文案，并透传规范化语言标签给 OP / GI SDK；小游戏自身文案是否切换取决于游戏包内的多语言资源。
- 升级 SDK 时需同步检查 `SUDGI`、`SUDOPWrappedClientKit`、`SUDGIWrapper`、可选广告适配器及版本发布说明。

# 构建、测试与发布检查

运行单元测试（iOS 模拟器）：

```shell
cd project/Example/QuickStart
xcodebuild test \
  -workspace QuickStart.xcworkspace \
  -scheme QuickStart \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO
```

验证 Release 编译：

```shell
cd project/Example/QuickStart
xcodebuild build \
  -workspace QuickStart.xcworkspace \
  -scheme QuickStart \
  -configuration Release \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO
```

发布前至少确认：

- 已替换 Demo 的 OP / GI 应用参数、服务端地址、用户 ID 和房间 ID；
- 正式 Bundle Identifier 已在对应控制台登记；
- 证书与描述文件由安全环境管理，未提交私钥或服务端密钥；
- 根据实际业务需要决定是否引入广告适配器，并完成隐私合规（ATT / 隐私配置）流程；
- `Info.plist` 权限说明按实际功能裁剪（相机、相册、麦克风等）；
- 真机完整验证 OP 与 GI 的首次进入、横竖屏切换、切后台恢复、切换游戏、主动退出、断网与凭证过期场景；
- 日志中不包含 App Token、`userSignature`、短期 `code` 或服务端密钥。

# 在线文档

## OP（OpenPaaS）文档

- [OpenPaaS 接入前准备](https://developer.sud.tech/openpaas/app/guide/guide-dev/start.html)：客户端、业务服务端、控制台配置及密钥责任边界。
- [iOS 端快速接入](https://developer.sud.tech/openpaas/app/guide/guide-dev/quick-integration/client/ios-quick-start.html)：SDK 依赖、初始化、`auth`、`startGame`、广告和生命周期。
- [OpenPaaS 控制台](https://developer.sud.tech/openpaas/app/guide/guide-dev/op-console.html)：申请应用参数、登记 Bundle Identifier 及管理配置。
- [服务端生成 userSignature](https://developer.sud.tech/openpaas/app/guide/guide-dev/quick-integration/server/data-security/user-signature-guide.html)：签名载荷、有效期和服务端生成要求。
- [`SUDOP startGame` iOS API](https://developer.sud.tech/openpaas/app/client-api/ios-api-reference/sudop/startGame.html)：按游戏 ID 启动、回调、View 挂载与任务销毁。

## GI（Game Interaction）文档

- [GI iOS 快速开始](https://github.com/SudTechnology/sud-mgp-doc/blob/master/zh-CN/app/Client/StartUp-iOS.md)：`getCode -> initSDK -> loadMG` 接入时序。
- [GI 文档 GitHub 仓库](https://github.com/SudTechnology/sud-mgp-doc)：在线文档源文件与客户端文档索引。
- [游戏语言参数](https://docs.sud.tech/zh-CN/app/Client/Languages/)：`loadMG` 的语言代码说明。
- [游戏 View 与安全区](https://github.com/SudTechnology/sud-mgp-doc/blob/master/zh-CN/app/Client/API/ISudFSMMG/onGetGameViewInfo.md)：`view_size` 和 `view_game_rect` 回调格式。
- [App 向游戏发送状态（APPFST）](https://docs.sud.tech/zh-CN/app/Client/APPFST/)：加入、准备、队伍、麦克风等 App 状态。
- [游戏向 App 回调状态（MGFSM）](https://docs.sud.tech/zh-CN/app/Client/MGFSM/)：游戏状态和玩家状态回调。

在线文档会随 SDK 更新。升级 SDK 前应以对应版本的发布说明和 API 文档为准，并重新验证接口与依赖配置。

# 常见问题

## CocoaPods 找不到 `SUDGI (~> 3.3.0)`

确认 `Podfile` 顶部已配置 SUD 公开 Specs 源 `source 'https://github.com/SUD-GLOBAL/Specs.git'`（位于 CocoaPods CDN 源之前），并执行 `pod install --repo-update`。该 Specs 仓库为公开仓库，无需凭据。

## OP 列表能打开，但进入游戏鉴权失败

依次检查 `opAppBaseURL`、App Token 有效期、签名中的 `appId` 与用户 ID、`userSignature` 有效期，以及控制台登记的 Bundle Identifier 是否与当前安装的应用一致。更换 `opAppId` 后请卸载重装或清理本地 `NSUserDefaults` 会话，避免复用旧 `opAppId` 缓存的会话。

## 游戏 View 不显示、被遮挡或布局异常

- 确认在主线程将 SDK 回调的 View 添加到可见且非零尺寸的容器视图；
- GI 场景需检查 `onGetGameViewInfo` 返回的 `view_game_rect` 安全区数值是否与顶栏/底栏高度匹配；
- OP 场景需确保右上角胶囊控件在游戏 View 之上，且 `getMenuButtonBoundingClientRect` 返回了正确的坐标矩形。

## 切后台或退出后仍有声音或网络请求

- OP：确认已监听前后台通知转发 `start / play / pause / stop`，并在退出和 `dealloc` 时调用 `[gameTask destroy]`、`[gameHandle destroy]` 与 `[apiClient cancelAll]`；
- GI：确认转发 `playMG / pauseMG`，并在退出房间、页面出栈和 `dealloc` 时调用 `cancelPendingRequests` 与 `[gameManager destroyGame]`。
