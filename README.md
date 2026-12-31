[中文文档](./zh_README.md)

# Hello-SUD-OpenPaaS-iOS

This project contains two independent iOS game integration examples:

- **OP (OpenPaaS)** uses `SUDOP` to fetch the platform catalog, authenticate the current user, and launch a game.
- **GI (Game Interaction)** uses `SUDGI` to load an interactive game by `gameId + roomId` and exchange states between the host app and the game.

Both paths share the `SUDGI` SDK binary, while separating host capabilities into `SUDOPWrappedClientKit` (OP) and `SUDGIWrapper` (GI), with independent entry screens, configuration values, credentials, and lifecycle APIs. An OP `userSignature` cannot be used as a GI short-lived `code`.

## OP and GI at a glance

| Item | OP (OpenPaaS) | GI (Game Interaction) |
| --- | --- | --- |
| SDK entry | `<SUDGI/SUDOP.h>` (`SUDOP`) | `<SUDGI/SUDGI.h>` (`SUDGI`) |
| Demo entry | `OPListViewController` | `GIQuickStartViewController` |
| Catalog | Paginated `[SUDOP getGameListWithSelectionId:options:completion:]` | Local demo data in `GIGameRepository` |
| Credential | Backend-issued `userSignature` | Backend-issued short-lived `code` |
| Launch input | `gameId`, language | `gameId`, `roomId`, language, `code` |
| Launch API | `[SUDOP startGame:language:...]` | `[SUDGI loadMG:fsmMG:]` |
| Lifecycle | `start / play / pause / stop / destroy` | `playMG / pauseMG / destroyMG` |
| Host bridge | `SUDOPWrappedClientDelegate` (`SUDOPWrappedClientKit`) | `SudFSTAPPDecorator` and `SudFSMMGDecorator` (`SUDGIWrapper`) |

## Requirements

- iOS 15.0+
- Xcode with the iOS SDK
- CocoaPods for the bundled QuickStart workspace and local Pods

The shared SDK version is declared in `project/Example/QuickStart/Podfile`; the current value is `SUDGI ~> 3.3.0`.

## Run the demo

From the repository root:

```shell
cd project/Example/QuickStart
pod install --repo-update
open QuickStart.xcworkspace
```

1. Open the generated `QuickStart.xcworkspace` rather than `QuickStart.xcodeproj`.
2. Select the `QuickStart` scheme and an iOS 15.0+ simulator or device. Configure your Development Team and signing before running on a physical device.
3. Choose **Language settings**, **OpenPaaS Game**, or **GI Game** on the home screen.

Command-line build and unit tests:

```shell
cd project/Example/QuickStart
xcodebuild test \
  -workspace QuickStart.xcworkspace \
  -scheme QuickStart \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO
```

## Project layout

```text
project/
├── Example/QuickStart/
│   ├── Podfile                                   # SDK and local Pod dependencies
│   ├── QuickStart.xcworkspace                    # Xcode workspace
│   ├── QuickStart/
│   │   ├── AppDelegate.m / SceneDelegate.m       # Window setup and language restoration
│   │   ├── ViewController.m                      # Home screen (build info, language, OP/GI entries)
│   │   ├── Common/
│   │   │   ├── SUDDemoAppConfig.{h,m}            # OP and GI demo configuration
│   │   │   ├── SUDDemoLanguageManager.{h,m}      # Runtime language switching & tag normalization
│   │   │   └── SUDNavigationController.{h,m}     # Orientation and status-bar forwarding
│   │   ├── Main/
│   │   │   └── SUDLanguageSettingsViewController.{h,m} # Language settings screen
│   │   ├── OP/                                   # Complete OP flow
│   │   │   ├── Data/                             # OPSession model and NSUserDefaults store
│   │   │   ├── Net/                              # Login and userSignature requests
│   │   │   ├── Repository/                       # Pagination, deduplication, cancellation
│   │   │   └── UI/                               # OPListViewController / OPGameViewController / OPPresentation
│   │   ├── ClientHandler/
│   │   │   └── DemoWrappedClientHandler.{h,m}    # OP game-to-app host bridge
│   │   ├── Game/                                 # OP capsule, game info sheet & detail view
│   │   ├── GI/                                   # Complete GI flow
│   │   │   ├── Data/                             # GIGameModel / GIGameRepository
│   │   │   ├── GIGameEventHandler.{h,m}          # getCode, safe area, and state hooks
│   │   │   ├── UI/                               # GIQuickStartViewController / GIGameRoomViewController
│   │   │   └── Widget/                           # Room top/bottom bars, game picker & more sheet
│   │   ├── Assets.xcassets/                      # Image and icon assets
│   │   └── *.lproj/Localizable.strings           # Localized strings for 7 languages
│   └── QuickStartTests/                          # Unit tests for OP and language modules
├── SUDOPWrappedClientKit/                        # OP host UI, media & permission wrapper Pod
└── SUDGIWrapper/                                 # GI state decorators & lifecycle helper Pod
```

The root screen is `ViewController`. It only routes to Language Settings, OP, or GI; OP and GI business modules do not call each other.

## Installation and wrapper modules

### CocoaPods (recommended)

SUD SDK podspecs are published in the SUD public Specs repository. Keep the CocoaPods CDN source for third-party dependencies. Add the following to your `Podfile`:

```ruby
source 'https://github.com/SUD-GLOBAL/Specs.git'
source 'https://cdn.cocoapods.org/'

platform :ios, '15.0'
use_frameworks!

sdk_version = '3.3.0'

target 'YourAppTarget' do
  pod 'SUDGI', "~> #{sdk_version}"

  # Optional: enable ad adapter when advertising is required
  # pod 'SUDM/admob', "~> #{sdk_version}"

  # OP default host wrapper (as needed)
  pod 'SUDOPWrappedClientKit', :path => '../../SUDOPWrappedClientKit/'

  # GI state and lifecycle wrapper (as needed)
  pod 'SUDGIWrapper', :path => '../../SUDGIWrapper/'
end
```

Notes:

- `SUDGI` automatically brings in `SUDCoreKit` and `SUDReport`; you do not need to declare them separately.
- `SUDOPWrappedClientKit` provides default host implementations for Toast, Modal, ActionSheet, image picking/preview/saving, video playback, and permission dialogs.
- `SUDGIWrapper` provides `SudGameManager`, `SudGameBaseEventHandler`, `SudFSTAPPDecorator`, `SudFSMMGDecorator`, and GI state models.
- When enabling AdMob advertising (`pod 'SUDM/admob', '~> 3.3.0'`), configure `GADApplicationIdentifier` and the applicable `SKAdNetworkItems` in your app's `Info.plist`. Omit ad adapters if not required.
- To develop against local SDKs, place the SDK artifacts in `project/SUDSDK/`, uncomment the local SDK lines in the `Podfile`, comment out the remote SDK lines, and run `pod install`. Do not enable both local and remote declarations for the same SDK.

Run:

```shell
pod install --repo-update
```

### Swift Package Manager (SDK / OP wrapper)

In Xcode, choose **File > Add Package Dependencies…** and add the required products:

| Package URL | Dependency rule | Product |
| --- | --- | --- |
| `https://github.com/SUD-GLOBAL/sud-gi-ios.git` | Exact Version `3.3.0` | `SUDOPWrappedClientKit` |
| `https://github.com/SUD-GLOBAL/sud-gi-ios.git` | Exact Version `3.3.0` | `SUDGI` |
| `https://github.com/SUD-GLOBAL/sud-m-ios.git` | Exact Version `3.3.0` | `SUDM-admob` |

Use only one package manager (CocoaPods or SwiftPM) per target. When adding `SUDM-admob`, add `-ObjC` under **Other Linker Flags** while keeping `$(inherited)`.

### Imports

Objective-C:

```objc
#import <SUDGI/SUDOP.h>
#import <SUDGI/SUDGI.h>
#import <SUDOPWrappedClientKit/SUDOPWCKDefaultWrappedClient.h>
#import <SUDGIWrapper/SUDGIWrapper.h>
```

Swift:

```swift
import SUDGI
import SUDOPWrappedClientKit
```

# OP (OpenPaaS) integration

## When to use OP

The OP example covers the following flow:

- fetch the game list for the current application or selection from OpenPaaS;
- sign in through the application's own account system;
- obtain a `userSignature` from the application backend;
- call `[SUDOP initializeWithConfiguration:completion:]` to initialize the SDK;
- call `[SUDOP authWithUserSignature:completion:]` to synchronize the user's login state;
- call `[SUDOP startGame:language:...]` to launch the selected game.

## Key files

```text
project/Example/QuickStart/QuickStart/
├── OP/
│   ├── Data/
│   │   ├── OPSession.{h,m}                       # Local session model & expiry validation
│   │   └── OPSessionStore.{h,m}                  # NSUserDefaults session & Idempotency-Key store
│   ├── Net/
│   │   └── OPApiClient.{h,m}                     # /api/auth/login & /api/openpaas/user-signature
│   ├── Repository/
│   │   └── OPRepository.{h,m}                    # Pagination, deduplication, cancellation
│   └── UI/
│       ├── OPPresentation.{h,m}                  # Localized name/icon fallback
│       ├── OPListViewController.{h,m}            # SDK init, 3-column catalog, empty/retry UI
│       └── OPGameViewController.{h,m}            # Game container, orientation, capsule, lifecycle
├── ClientHandler/
│   └── DemoWrappedClientHandler.{h,m}            # Host bridge subclassing SUDOPWCKDefaultWrappedClient
└── Game/
    ├── SUDDemoCapsuleView.{h,m}                  # Top-right capsule (more / close)
    ├── SUDOPDemoGameInfoSheetView.{h,m}          # Capsule "More" sheet (re-enter / game info)
    └── SUDDemoGameInfoViewController.{h,m}       # Game details screen
```

## Configure OP

Update `project/Example/QuickStart/QuickStart/Common/SUDDemoAppConfig.m`:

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

- `opAppId` and `opAppKey` initialize `SUDOP` and must match the registered iOS app.
- `opSelectionId` scopes the catalog. An empty value falls back to `[SUDOP getGameListWithOptions:completion:]`.
- `opAppBaseURL` is the application's own backend address.
- Replace demo values and register the production Bundle Identifier (`PRODUCT_BUNDLE_IDENTIFIER`) before release.

## Application backend

`OPApiClient` demonstrates:

```text
POST /api/auth/login
POST /api/openpaas/user-signature
```

`/api/auth/login` is the application's own guest login endpoint. It sends the configured OpenPaaS `appId` and an `Idempotency-Key` to avoid creating duplicate guest users. The returned App Token, expiry, and profile are stored locally; an expired session triggers a new login.

Request:

```http
POST /api/auth/login HTTP/1.1
Content-Type: application/json
Idempotency-Key: <stable-random-key-of-8-to-200-characters>

{
  "appId": "YOUR_OP_APP_ID"
}
```

Successful response (`200 OK`; `appTokenExpiresIn` is in seconds):

```json
{
  "appToken": "<opaque-app-token>",
  "appTokenExpiresIn": 2592000,
  "uid": 10000,
  "nickname": "Little Star",
  "avatarUrl": "https://cdn.example.com/avatars/10000/avatar.png",
  "casdoorBound": false
}
```

`/api/openpaas/user-signature` obtains the `userSignature` required for OP SDK authentication. It sends `Authorization: Bearer <App Token>` and verifies that the returned `appId` and user ID match the current session. HTTP 401 clears the session, signs in again, and retries once.

Request:

```http
POST /api/openpaas/user-signature HTTP/1.1
Authorization: Bearer <opaque-app-token>
Content-Type: application/json

{}
```

Successful response (`200 OK`; `expiresAt` is an ISO 8601 timestamp):

```json
{
  "appId": "YOUR_OP_APP_ID",
  "user": {
    "id": 10000,
    "name": "Little Star",
    "avatar": "https://cdn.example.com/avatars/10000/avatar.png"
  },
  "userSignature": "<short-lived-user-signature>",
  "expiresAt": "2026-10-15T12:00:00.000Z"
}
```

Both endpoints use the same error envelope for non-2xx responses:

```json
{
  "error": {
    "code": "APP_TOKEN_INVALID_OR_EXPIRED",
    "message": "App Token is invalid or expired",
    "requestId": "<request-id>"
  }
}
```

Generate `userSignature` on the backend. Keep encryption keys, application private keys, App Secret, and signing logic out of the IPA. Never put tokens, signatures, short-lived codes, or server keys in URLs, logs, or analytics.

## Permissions, orientation, and container setup

- Add the required privacy usage descriptions (`NSCameraUsageDescription`, `NSPhotoLibraryUsageDescription`, `NSMicrophoneUsageDescription`) in `Info.plist` / Build Settings.
- Enable portrait and landscape orientations in target settings and forward `supportedInterfaceOrientations` / `shouldAutorotate` from your root navigation controller (see `SUDNavigationController`) to the top view controller.
- Provide a visible full-screen `UIView` container for the game view; never hide it or give it a zero frame.

## Catalog and launch flow

Open the catalog with:

```objc
OPListViewController *vc = [[OPListViewController alloc] init];
[self.navigationController pushViewController:vc animated:YES];
```

```text
SUDOP initializeWithConfiguration:completion:
  -> fetch every page via OPRepository
  -> deduplicate by gameId and render the 3-column grid
  -> push OPGameViewController(gameId, gameName)
```

Pagination starts at page 0 with 20 records per page. The repository handles empty pages, non-advancing pages, duplicate IDs, cancellation, and stale callbacks.

`OPGameViewController` launches the selected game:

```text
ensure SUDOP initializeWithConfiguration has succeeded
  -> check whether SUDOP authWithUserSignature has succeeded in this SDK lifecycle
  -> if not, restore a valid local session (or POST /api/auth/login), fetch a fresh userSignature, and call authWithUserSignature
  -> SUDOP startGame:language:didGameViewCreated:didGameHandleCreated:progress:completion:
  -> mount the game view on the main thread and keep the top-right capsule on top
  -> store gameHandle, attach permission/exit/state listeners, register DemoWrappedClientHandler, and apply gameInfo.deviceOrientation
```

After `authWithUserSignature:` succeeds once, later launches in the same SDK lifecycle skip re-authentication until `SUDOPAuthInvalidatedListener` fires. Never cache an expired `userSignature`. Replace `OPApiClient` and `OPSessionStore` with your production account layer while keeping the login -> backend signature -> SDK auth boundary.

## OP lifecycle and migration

`OPGameViewController` observes app foreground/background notifications and forwards them to `id<SUDRTGameHandle>` (`start:`, `play`, `pause`, `stop:`). Before leaving the screen (capsule close, `onQueryExit:result:`, `viewWillDisappear` pop, or `dealloc`), cancel pending requests, destroy `gameTask` and `gameHandle`, remove the game view, and restore portrait orientation.

When migrating, include `OP/`, `ClientHandler/DemoWrappedClientHandler`, `Game/` capsule/info components, `SUDOPWrappedClientKit`, localization and assets, backend signature endpoints, and real business implementations for payment and user profile callbacks.

# GI (Game Interaction) integration

## Key files

```text
project/Example/QuickStart/QuickStart/GI/
├── Data/
│   ├── GIGameModel.{h,m}                         # GI game model
│   └── GIGameRepository.{h,m}                    # Local 26-game demo catalog
├── GIGameEventHandler.{h,m}                      # Subclass of SudGameBaseEventHandler
├── UI/
│   ├── GIQuickStartViewController.{h,m}          # Room input and 3-column game grid
│   └── GIGameRoomViewController.{h,m}            # Room container, safe area, game switching
└── Widget/
    ├── GIGameRoomTopView.{h,m}                   # Room header (name, room ID, game picker, more)
    ├── GIGameRoomBottomView.{h,m}                # Room bottom bar demo UI
    ├── GIGameModeSheetView.{h,m}                 # Game picker / close game sheet
    └── GIGameRoomMoreSheetView.{h,m}             # Top-sliding "Leave room" panel
```

## Configure GI

Update `project/Example/QuickStart/QuickStart/Common/SUDDemoAppConfig.m`:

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

`giAppId`, `giAppKey`, and `giGameIsTestEnv` must match your registered GI application and environment. `giLoginURL` issues short-lived codes. Replace the random demo user ID (`[GIGameEventHandler demoUserId]`) with a stable unique ID from your account system, and register your final Bundle Identifier in the SUD console.

## GI login endpoint

`GIGameEventHandler` posts:

```json
{
  "user_id": "business user ID",
  "app_id": "GI App ID"
}
```

and parses:

```json
{
  "ret_code": 0,
  "data": {
    "code": "short-lived backend code"
  }
}
```

Always fetch a fresh code when requested, keep App Secret and signing logic on the backend, cancel pending requests on exit/switch, ignore stale callbacks, and let `onExpireCode:dataJson:` refresh via `updateCode:`.

## Room, container, and launch flow

Open the GI lobby:

```objc
GIQuickStartViewController *vc = [[GIQuickStartViewController alloc] init];
[self.navigationController pushViewController:vc animated:YES];
```

Or enter a room directly:

```objc
GIGameRoomViewController *vc = [[GIGameRoomViewController alloc] initWithRoomId:roomId gameId:gameId];
[self.navigationController pushViewController:vc animated:YES];
```

Launch pipeline (orchestrated by `SudGameManager`):

```text
destroy previous game and bump loadGeneration
  -> request short-lived code via GIGameEventHandler
  -> [SUDGI initSDK:paramModel listener:]
  -> [SUDGI loadMG:paramModel fsmMG:sudFSMMGDecorator]
  -> bind id<ISUDFSTAPP> to sudFSTAPPDecorator
```

Passing `gameId <= 0` closes the current game. `GIGameRepository` contains static demo entries; replace it with your own catalog service or enter `GIGameRoomViewController` directly. Keep `roomId` stable for the room lifetime and avoid personal or mutable values.

## GI lifecycle, safe area, and states

Configure game UI and safe area in `GIGameEventHandler` before loading:

```objc
- (nonnull GameCfgModel *)onGetGameCfg {
    GameCfgModel *cfg = [GameCfgModel defaultCfgModel];
    cfg.ui.ping.hide = NO;
    return cfg;
}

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

- Forward `viewWillAppear:` / `viewWillDisappear:` to `playMG` / `pauseMG` (`SudFSTAPPDecorator` also listens to app active/resign notifications).
- Call `cancelPendingRequests` and `[gameManager destroyGame]` on every exit, pop, and `dealloc` path.
- Send host states via `SudFSTAPPDecorator` and handle game/player callbacks via `SudFSMMGListener`. Do not destroy the room immediately after sending a network-backed state.

# Running OP and GI together

- Keep OP (`op*`) and GI (`gi*`) configuration separate.
- OP `userSignature` and GI short-lived `code` are not interchangeable.
- OP fetches its catalog through `SUDOP`; the GI demo uses local static data.
- Each screen owns and destroys its own game instance; do not share one global singleton for both.
- In-app language settings update Demo and `SUDOPWrappedClientKit` strings and forward normalized language tags to OP/GI SDKs; embedded game text depends on the game's own localization resources.
- Review `SUDGI`, `SUDOPWrappedClientKit`, `SUDGIWrapper`, optional ad adapters, and release notes together when upgrading.

# Build, test, and release checks

Run unit tests on Simulator:

```shell
cd project/Example/QuickStart
xcodebuild test \
  -workspace QuickStart.xcworkspace \
  -scheme QuickStart \
  -destination 'platform=iOS Simulator,name=iPhone 17 Pro' \
  CODE_SIGNING_ALLOWED=NO
```

Verify Release build:

```shell
cd project/Example/QuickStart
xcodebuild build \
  -workspace QuickStart.xcworkspace \
  -scheme QuickStart \
  -configuration Release \
  -destination 'generic/platform=iOS Simulator' \
  CODE_SIGNING_ALLOWED=NO
```

Before release, replace demo values, register the final Bundle Identifier, keep signing credentials and server secrets outside version control, include only required ad adapters with proper privacy consent, minimize `Info.plist` permission descriptions, test both OP and GI flows on real devices, and confirm logs contain no tokens, signatures, short-lived codes, or server keys.

# Online documentation

## OP (OpenPaaS)

- [Integration prerequisites](https://developer.sud.tech/en/openpaas/app/guide/guide-dev/start.html) — client, backend, console, and key ownership.
- [iOS quick integration](https://developer.sud.tech/en/openpaas/app/guide/guide-dev/quick-integration/client/ios-quick-start.html) — dependencies, initialization, `auth`, `startGame`, ads, and lifecycle.
- [OpenPaaS console](https://developer.sud.tech/openpaas/app/guide/guide-dev/op-console.html) — application values and Bundle Identifier registration.
- [Generate userSignature](https://developer.sud.tech/openpaas/app/guide/guide-dev/quick-integration/server/data-security/user-signature-guide.html) — backend payload, expiry, and generation requirements.
- [`SUDOP startGame` iOS API](https://developer.sud.tech/openpaas/app/client-api/ios-api-reference/sudop/startGame.html) — launch callbacks, view mounting, and task cleanup.

## GI (Game Interaction)

- [GI iOS quick start](https://github.com/SudTechnology/sud-mgp-doc/blob/master/en-US/app/Client/StartUp-iOS.md) — `getCode -> initSDK -> loadMG` sequence.
- [GI documentation source](https://github.com/SudTechnology/sud-mgp-doc) — source files and client documentation index.
- [Game language parameter](https://docs.sud.tech/en-US/app/Client/Languages/) — language passed to `loadMG`.
- [Game View and safe area](https://github.com/SudTechnology/sud-mgp-doc/blob/master/en-US/app/Client/API/ISudFSMMG/onGetGameViewInfo.md) — `view_size` and `view_game_rect`.
- [App-to-game states (APPFST)](https://docs.sud.tech/en-US/app/Client/APPFST/) — join, ready, team, microphone, and other host states.
- [Game-to-app states (MGFSM)](https://docs.sud.tech/en-US/app/Client/MGFSM/) — game and player callbacks.

Online documentation evolves with the SDK. Always check the documentation matching your SDK version when upgrading.

# Troubleshooting

## CocoaPods cannot find `SUDGI (~> 3.3.0)`

Ensure `source 'https://github.com/SUD-GLOBAL/Specs.git'` appears before the CocoaPods CDN source in your `Podfile` and run `pod install --repo-update`. The SUD Specs repository is public and requires no credentials.

## OP catalog works, but game authentication fails

Check `opAppBaseURL`, App Token validity, `appId`/user ID consistency in the signature response, `userSignature` expiry, and whether the installed Bundle Identifier matches the console record. After changing `opAppId`, reinstall or clear persisted `NSUserDefaults` session data.

## The game View is blank or misplaced

- Mount the game view on the main thread into a visible container with non-zero bounds.
- Check GI `onGetGameViewInfo` safe-area insets against top/bottom bars.
- In OP, keep the capsule view above the game container and return accurate bounds from `getMenuButtonBoundingClientRect`.

## Audio or requests continue after exit

- OP: observe foreground/background notifications (`start / play / pause / stop`) and destroy `gameTask`, `gameHandle`, and pending `OPApiClient` requests on exit/`dealloc`.
- GI: forward `playMG / pauseMG` and call `cancelPendingRequests` + `[gameManager destroyGame]` on every exit path.
