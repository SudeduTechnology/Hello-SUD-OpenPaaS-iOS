//
//  OPGameViewController.m
//  QuickStart
//

#import "OPGameViewController.h"
#import <Masonry/Masonry.h>
#import <SVProgressHUD/SVProgressHUD.h>
#import <SUDGI/SUDOP.h>
#import <SUDOPWrappedClientKit/SUDOPWCKLanguageHelper.h>
#import "SUDDemoAppConfig.h"
#import "SUDDemoLanguageManager.h"
#import "OPApiClient.h"
#import "DemoWrappedClientHandler.h"
#import "SUDDemoCapsuleView.h"
#import "SUDOPDemoGameInfoSheetView.h"
#import "SUDDemoGameInfoViewController.h"

static BOOL gOPAuthSucceeded = NO;

@interface OPGameViewController () <SUDOPAuthInvalidatedListener, SUDRTGameQueryExitListener, SUDRTGameStateChangeListener>
@property (nonatomic, copy) NSString *gameId;
@property (nonatomic, copy, nullable) NSString *gameName;

@property (nonatomic, strong) UIView *gameContainerView;
@property (nonatomic, strong) SUDDemoCapsuleView *capsuleView;

@property (nonatomic, strong) OPApiClient *apiClient;
@property (nonatomic, strong) DemoWrappedClientHandler *wrappedClientHandler;
@property (nonatomic, strong, nullable) id<SUDOPGameTask> gameTask;
@property (nonatomic, strong, nullable) id<SUDRTGameHandle> gameHandle;
@property (nonatomic, strong, nullable) UIView *activeGameView;

@property (nonatomic, assign) NSUInteger loadSequence;
@property (nonatomic, assign) BOOL isDestroyed;
@property (nonatomic, assign) UIInterfaceOrientationMask allowedOrientations;
@end

@implementation OPGameViewController

- (instancetype)initWithGameId:(NSString *)gameId gameName:(nullable NSString *)gameName {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _gameId = [gameId copy] ?: @"";
        _gameName = [gameName copy];
        _allowedOrientations = UIInterfaceOrientationMaskPortrait;
    }
    return self;
}

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self teardownGameResources];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.apiClient = [[OPApiClient alloc] init];

    [self setupUI];
    [self setupWrappedClient];
    [self registerLifecycleObservers];

    [SUDOP setAuthInvalidatedListener:self];

    if (self.gameId.length == 0) {
        [self exitGame];
        return;
    }
    [self startOrReloadGame];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    if (self.isMovingFromParentViewController || self.isBeingDismissed) {
        [self teardownGameResources];
        [self updateOrientationMask:UIInterfaceOrientationMaskPortrait];
    }
}

- (BOOL)prefersStatusBarHidden {
    return (self.allowedOrientations == UIInterfaceOrientationMaskLandscape);
}

- (BOOL)shouldAutorotate {
    return YES;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return self.allowedOrientations;
}

#pragma mark - UI

- (void)setupUI {
    self.gameContainerView = [[UIView alloc] init];
    self.gameContainerView.backgroundColor = [UIColor whiteColor];
    [self.view addSubview:self.gameContainerView];
    [self.gameContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];

    self.capsuleView = [[SUDDemoCapsuleView alloc] init];
    [self.capsuleView setLeftImage:[UIImage imageNamed:@"game_more"]];
    [self.capsuleView setRightImage:[UIImage imageNamed:@"game_exit"]];
    __weak typeof(self) weakSelf = self;
    self.capsuleView.leftActionBlock = ^{
        [weakSelf onTapCapsuleMore];
    };
    self.capsuleView.rightActionBlock = ^{
        [weakSelf exitGame];
    };
    [self.view addSubview:self.capsuleView];
    [self.capsuleView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(8);
        make.right.equalTo(self.view.mas_safeAreaLayoutGuideRight).offset(-12);
        make.width.mas_equalTo(86);
        make.height.mas_equalTo(32);
    }];
}

- (void)setupWrappedClient {
    self.wrappedClientHandler = [[DemoWrappedClientHandler alloc] initWithSessionStore:self.apiClient.sessionStore];
    self.wrappedClientHandler.viewController = self;
    self.wrappedClientHandler.gameView = self.gameContainerView;
    __weak typeof(self) weakSelf = self;
    self.wrappedClientHandler.boundRectBlock = ^CGRect{
        if (!weakSelf) {
            return CGRectZero;
        }
        return [weakSelf.capsuleView convertRect:weakSelf.capsuleView.bounds toView:weakSelf.view];
    };
}

- (void)registerLifecycleObservers {
    NSNotificationCenter *nc = [NSNotificationCenter defaultCenter];
    [nc addObserver:self selector:@selector(handleAppDidBecomeActive) name:UIApplicationDidBecomeActiveNotification object:nil];
    [nc addObserver:self selector:@selector(handleAppWillResignActive) name:UIApplicationWillResignActiveNotification object:nil];
    [nc addObserver:self selector:@selector(handleAppDidEnterBackground) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [nc addObserver:self selector:@selector(handleAppWillEnterForeground) name:UIApplicationWillEnterForegroundNotification object:nil];
}

#pragma mark - Launch Pipeline

- (void)startOrReloadGame {
    self.isDestroyed = NO;
    [self cleanupActiveGameOnly];
    NSUInteger sequence = ++self.loadSequence;

    SUDOPSDKConfiguration *config = [[SUDOPSDKConfiguration alloc] init];
    config.appId = [SUDDemoAppConfig opAppId];
    config.appKey = [SUDDemoAppConfig opAppKey];

    __weak typeof(self) weakSelf = self;
    [SUDOP initializeWithConfiguration:config completion:^(NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self || self.isDestroyed || sequence != self.loadSequence) {
                return;
            }
            if (error) {
                [self showLoadFailureWithCode:error.code];
                return;
            }
            [self authenticateIfNeededForSequence:sequence];
        });
    }];
}

- (void)authenticateIfNeededForSequence:(NSUInteger)sequence {
    if (gOPAuthSucceeded) {
        [self launchGameForSequence:sequence];
        return;
    }
    __weak typeof(self) weakSelf = self;
    [self.apiClient requestUserSignatureWithCompletion:^(OPUserSignatureResponse * _Nullable response, NSInteger errorCode, NSString * _Nullable errorMessage) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self || self.isDestroyed || sequence != self.loadSequence) {
            return;
        }
        if (!response || response.userSignature.length == 0) {
            [self showLoadFailureWithCode:(errorCode != 0 ? errorCode : -1)];
            return;
        }
        [SUDOP authWithUserSignature:response.userSignature completion:^(NSError * _Nullable error) {
            dispatch_async(dispatch_get_main_queue(), ^{
                __strong typeof(weakSelf) innerSelf = weakSelf;
                if (!innerSelf || innerSelf.isDestroyed || sequence != innerSelf.loadSequence) {
                    return;
                }
                if (error) {
                    [innerSelf showLoadFailureWithCode:error.code];
                    return;
                }
                gOPAuthSucceeded = YES;
                [innerSelf launchGameForSequence:sequence];
            });
        }];
    }];
}

- (void)launchGameForSequence:(NSUInteger)sequence {
    NSString *languageTag = [[SUDDemoLanguageManager sharedManager] currentSDKLanguageTag];
    __weak typeof(self) weakSelf = self;

    self.gameTask = [SUDOP startGame:self.gameId
                            language:languageTag
                  didGameViewCreated:^(UIView * _Nonnull gameView) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self || self.isDestroyed || sequence != self.loadSequence) {
                [gameView removeFromSuperview];
                return;
            }
            [self.activeGameView removeFromSuperview];
            self.activeGameView = gameView;
            gameView.translatesAutoresizingMaskIntoConstraints = NO;
            [self.gameContainerView addSubview:gameView];
            [gameView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(self.gameContainerView);
            }];
            [self.view bringSubviewToFront:self.capsuleView];
        });
    }
                didGameHandleCreated:^(id<SUDRTGameHandle> _Nonnull gameHandle, SUDOPGameInfo * _Nonnull gameInfo) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self || self.isDestroyed || sequence != self.loadSequence) {
                [gameHandle destroy];
                return;
            }
            self.gameHandle = gameHandle;
            [gameHandle setGameQueryPermissionListener:self.wrappedClientHandler];
            [gameHandle setGameQuerySystemPermissionListener:self.wrappedClientHandler];
            [gameHandle setGameQueryExitListener:self];
            [gameHandle setGameStateListener:self];
            [SUDOP registerWrappedClientWithGameHandle:gameHandle clientDelegate:self.wrappedClientHandler];
            [self applyOrientationFromGameInfo:gameInfo];
        });
    }
                            progress:^(NSInteger progress) {
        NSLog(@"OPGameViewController loading progress: %ld", (long)progress);
    }
                          completion:^(id<SUDOPGameHandleProvider> _Nullable gameHandleProvider, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self || self.isDestroyed || sequence != self.loadSequence) {
                return;
            }
            if (error) {
                [self showLoadFailureWithCode:error.code];
                return;
            }
        });
    }];
}

- (void)showLoadFailureWithCode:(NSInteger)code {
    NSString *message = [NSString stringWithFormat:SUDLocalizedString(@"op_game_start_failed"), (long)code];
    [SVProgressHUD showErrorWithStatus:message];
}

#pragma mark - Orientation

- (void)applyOrientationFromGameInfo:(nullable SUDOPGameInfo *)gameInfo {
    NSString *orientation = gameInfo.deviceOrientation;
    if ([orientation isEqualToString:@"landscape"]) {
        [self updateOrientationMask:UIInterfaceOrientationMaskLandscape];
    } else if ([orientation isEqualToString:@"auto"]) {
        [self updateOrientationMask:UIInterfaceOrientationMaskAllButUpsideDown];
    } else {
        [self updateOrientationMask:UIInterfaceOrientationMaskPortrait];
    }
}

- (void)updateOrientationMask:(UIInterfaceOrientationMask)mask {
    if (self.allowedOrientations == mask) {
        return;
    }
    self.allowedOrientations = mask;
    [self setNeedsStatusBarAppearanceUpdate];
    if (@available(iOS 16.0, *)) {
        [self setNeedsUpdateOfSupportedInterfaceOrientations];
        UIWindowScene *windowScene = self.view.window.windowScene;
        if (windowScene) {
            UIWindowSceneGeometryPreferencesIOS *prefs = [[UIWindowSceneGeometryPreferencesIOS alloc] initWithInterfaceOrientations:mask];
            [windowScene requestGeometryUpdateWithPreferences:prefs errorHandler:^(NSError * _Nonnull error) {
                NSLog(@"OPGameViewController geometry update error: %@", error.localizedDescription);
            }];
        }
    } else {
        UIInterfaceOrientation target = (mask == UIInterfaceOrientationMaskLandscape)
            ? UIInterfaceOrientationLandscapeRight
            : UIInterfaceOrientationPortrait;
        [[UIDevice currentDevice] setValue:@(target) forKey:@"orientation"];
        [UIViewController attemptRotationToDeviceOrientation];
    }
}

#pragma mark - Capsule Actions

- (void)onTapCapsuleMore {
    NSString *languageTag = [[SUDDemoLanguageManager sharedManager] currentSDKLanguageTag];
    __weak typeof(self) weakSelf = self;
    [SUDOP getGameInformationWithGameID:self.gameId
                               language:languageTag
                             completion:^(SUDOPGameInformation * _Nullable gameInformation, NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self || self.isDestroyed) {
            return;
        }
        if (error || !gameInformation) {
            [SVProgressHUD showErrorWithStatus:error.localizedDescription ?: @"Unable to load game info"];
            return;
        }
        [self showGameInfoSheet:gameInformation];
    }];
}

- (void)showGameInfoSheet:(SUDOPGameInformation *)gameInformation {
    SUDOPDemoGameInfoSheetView *sheetView = [[SUDOPDemoGameInfoSheetView alloc] init];
    [sheetView setGameIconURLString:gameInformation.gameIcon placeholderImage:[UIImage imageNamed:@"icon_game_default"]];
    NSString *languageTag = [[SUDDemoLanguageManager sharedManager] currentSDKLanguageTag];
    NSString *gameName = [SUDOPWCKLanguageHelper localizedStringFromDictionary:gameInformation.gameName language:languageTag];
    if (gameName.length == 0) {
        gameName = self.gameName ?: self.gameId;
    }
    [sheetView setGameName:gameName];
    [sheetView setCompanyName:gameInformation.subjectName];
    [sheetView setReenterButtonImage:[UIImage imageNamed:@"game_restart"]];
    [sheetView setGameInfoButtonImage:[UIImage imageNamed:@"game_detail"]];

    __weak typeof(self) weakSelf = self;
    sheetView.reenterBlock = ^{
        [weakSelf startOrReloadGame];
    };
    sheetView.gameInfoBlock = ^{
        [SUDDemoGameInfoViewController presentFromViewController:weakSelf gameInformation:gameInformation];
    };
    [sheetView showInView:self.view];
}

- (void)exitGame {
    [self teardownGameResources];
    [self updateOrientationMask:UIInterfaceOrientationMaskPortrait];
    if (self.navigationController) {
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        [self dismissViewControllerAnimated:YES completion:nil];
    }
}

#pragma mark - Lifecycle & Listeners

- (void)handleAppDidBecomeActive {
    if (self.gameHandle && [self.gameHandle getGameState] == SUD_RT_GAME_STATE_RUNNING) {
        [self.gameHandle play];
    }
}

- (void)handleAppWillResignActive {
    if (self.gameHandle && [self.gameHandle getGameState] == SUD_RT_GAME_STATE_PLAYING) {
        [self.gameHandle pause];
    }
}

- (void)handleAppDidEnterBackground {
    if (self.gameHandle && [self.gameHandle getGameState] == SUD_RT_GAME_STATE_RUNNING) {
        [self.gameHandle stop:nil];
    }
}

- (void)handleAppWillEnterForeground {
    if (self.gameHandle && [self.gameHandle getGameState] == SUD_RT_GAME_STATE_WAITING) {
        [self.gameHandle start:nil];
    }
}

- (void)onAuthInvalidated {
    gOPAuthSucceeded = NO;
}

- (void)onQueryExit:(NSString *)appID result:(nullable NSString *)result {
    dispatch_async(dispatch_get_main_queue(), ^{
        [self exitGame];
    });
}

#pragma mark - Cleanup

- (void)cleanupActiveGameOnly {
    if (self.gameTask) {
        [self.gameTask destroy];
        self.gameTask = nil;
    }
    if (self.gameHandle) {
        [self.gameHandle setGameQueryExitListener:nil];
        [self.gameHandle setGameStateListener:nil];
        [self.gameHandle destroy];
        self.gameHandle = nil;
    }
    if (self.activeGameView) {
        [self.activeGameView removeFromSuperview];
        self.activeGameView = nil;
    }
}

- (void)teardownGameResources {
    self.isDestroyed = YES;
    self.loadSequence++;
    [self.apiClient cancelAll];
    [self cleanupActiveGameOnly];
}

@end
