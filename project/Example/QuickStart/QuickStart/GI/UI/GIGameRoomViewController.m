//
//  GIGameRoomViewController.m
//  QuickStart
//

#import "GIGameRoomViewController.h"
#import <Masonry/Masonry.h>
#import <SVProgressHUD/SVProgressHUD.h>
#import <SUDGIWrapper/SUDGIWrapper.h>
#import "SUDDemoAppConfig.h"
#import "SUDDemoLanguageManager.h"
#import "GIGameEventHandler.h"
#import "GIGameRoomTopView.h"
#import "GIGameRoomBottomView.h"
#import "GIGameModeSheetView.h"
#import "GIGameRoomMoreSheetView.h"

@interface GIGameRoomViewController ()
@property (nonatomic, copy) NSString *roomId;
@property (nonatomic, assign) int64_t gameId;

@property (nonatomic, strong) UIView *gameContainerView;
@property (nonatomic, strong) GIGameRoomTopView *topView;
@property (nonatomic, strong) GIGameRoomBottomView *bottomView;

@property (nonatomic, strong) SudGameManager *gameManager;
@property (nonatomic, strong) GIGameEventHandler *gameEventHandler;
@property (nonatomic, assign) BOOL hasLoadedInitialGame;
@end

@implementation GIGameRoomViewController

- (instancetype)initWithRoomId:(NSString *)roomId gameId:(int64_t)gameId {
    self = [super initWithNibName:nil bundle:nil];
    if (self) {
        _roomId = [roomId copy] ?: [SUDDemoAppConfig giDefaultRoomId];
        _gameId = gameId;
    }
    return self;
}

- (void)dealloc {
    [self destroyGame];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor blackColor];

    self.gameManager = [[SudGameManager alloc] init];
    self.gameEventHandler = [[GIGameEventHandler alloc] init];
    [self.gameManager registerGameEventHandler:self.gameEventHandler];

    [self setupUI];
}

- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    if (!self.hasLoadedInitialGame && CGRectGetWidth(self.gameContainerView.bounds) > 0) {
        self.hasLoadedInitialGame = YES;
        [self switchGameToId:self.gameId];
    }
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self.gameEventHandler.sudFSTAPPDecorator playMG];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.gameEventHandler.sudFSTAPPDecorator pauseMG];
    if (self.isMovingFromParentViewController || self.isBeingDismissed) {
        [self destroyGame];
    }
}

- (UIStatusBarStyle)preferredStatusBarStyle {
    return UIStatusBarStyleLightContent;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

#pragma mark - UI

- (void)setupUI {
    UIImageView *bgImageView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_room_bg"]];
    bgImageView.contentMode = UIViewContentModeScaleAspectFill;
    bgImageView.clipsToBounds = YES;
    [self.view addSubview:bgImageView];
    [bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];

    // Game container must remain visible at all times for SUDGI
    self.gameContainerView = [[UIView alloc] init];
    self.gameContainerView.backgroundColor = [UIColor clearColor];
    [self.view addSubview:self.gameContainerView];
    [self.gameContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];

    UIImageView *topMaskView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_room_top_mask"]];
    topMaskView.contentMode = UIViewContentModeScaleToFill;
    topMaskView.userInteractionEnabled = NO;
    [self.view addSubview:topMaskView];
    [topMaskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.trailing.equalTo(self.view);
        make.height.mas_equalTo(145);
    }];

    self.topView = [[GIGameRoomTopView alloc] init];
    [self.topView setRoomName:SUDLocalizedString(@"room_name")];
    [self.topView setRoomIdText:[NSString stringWithFormat:@"%@ %@", SUDLocalizedString(@"room_number"), self.roomId]];
    __weak typeof(self) weakSelf = self;
    self.topView.onTapSelectGame = ^{
        [weakSelf showGameModeSheet];
    };
    self.topView.onTapMore = ^{
        [weakSelf showMoreSheet];
    };
    [self.view addSubview:self.topView];
    [self.topView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.leading.trailing.equalTo(self.view);
        make.height.mas_equalTo(44);
    }];

    self.bottomView = [[GIGameRoomBottomView alloc] init];
    [self.view addSubview:self.bottomView];
    [self.bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.trailing.equalTo(self.view);
        make.bottom.equalTo(self.view.mas_safeAreaLayoutGuideBottom);
        make.height.mas_equalTo(54);
    }];
}

#pragma mark - Game Lifecycle

- (void)switchGameToId:(int64_t)newGameId {
    self.gameId = newGameId;
    [self destroyGame];
    if (newGameId <= 0) {
        return;
    }

    SudGameLoadConfigModel *config = [[SudGameLoadConfigModel alloc] init];
    config.appId = [SUDDemoAppConfig giAppId];
    config.appKey = [SUDDemoAppConfig giAppKey];
    config.isTestEnv = [SUDDemoAppConfig giGameIsTestEnv];
    config.gameId = newGameId;
    config.roomId = self.roomId;
    config.userId = [GIGameEventHandler demoUserId];
    config.language = [[SUDDemoLanguageManager sharedManager] currentSDKLanguageTag];
    config.gameView = self.gameContainerView;

    [self.gameManager loadGame:config success:^{
        NSLog(@"GI game loaded: %lld", newGameId);
    } fail:^(NSInteger errCode, NSString * _Nullable errMsg) {
        NSLog(@"GI game load failed: %ld %@", (long)errCode, errMsg);
        if (errMsg.length > 0) {
            [SVProgressHUD showErrorWithStatus:errMsg];
        }
    }];
}

- (void)destroyGame {
    [self.gameEventHandler cancelPendingRequests];
    [self.gameManager destroyGame];
}

#pragma mark - Sheets

- (void)showGameModeSheet {
    GIGameModeSheetView *sheet = [[GIGameModeSheetView alloc] init];
    sheet.playingGameId = self.gameId;
    __weak typeof(self) weakSelf = self;
    sheet.onSelectGame = ^(int64_t selectedGameId) {
        if (selectedGameId == weakSelf.gameId) {
            return;
        }
        [weakSelf switchGameToId:selectedGameId];
    };
    [sheet showInView:self.view];
}

- (void)showMoreSheet {
    GIGameRoomMoreSheetView *sheet = [[GIGameRoomMoreSheetView alloc] init];
    __weak typeof(self) weakSelf = self;
    sheet.onTapExitRoom = ^{
        [weakSelf destroyGame];
        if (weakSelf.navigationController) {
            [weakSelf.navigationController popViewControllerAnimated:YES];
        } else {
            [weakSelf dismissViewControllerAnimated:YES completion:nil];
        }
    };
    [sheet showInView:self.view];
}

@end
