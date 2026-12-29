//
//  GIGameEventHandler.m
//  QuickStart
//

#import "GIGameEventHandler.h"
#import "SUDDemoAppConfig.h"

@interface GIGameEventHandler ()
@property (nonatomic, strong, nullable) NSURLSessionDataTask *codeTask;
@end

@implementation GIGameEventHandler

+ (NSString *)demoUserId {
    static NSString *userId = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        uint32_t randomNum = 100000 + arc4random_uniform(900000);
        userId = [NSString stringWithFormat:@"%u", randomNum];
    });
    return userId;
}

- (void)cancelPendingRequests {
    [self.codeTask cancel];
    self.codeTask = nil;
}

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

- (void)onGetCode:(nonnull NSString *)userId
          success:(nonnull SudGmSuccessStringBlock)success
             fail:(nonnull SudGmFailedBlock)fail {
    if (userId.length == 0) {
        if (fail) {
            fail(-1, @"userId is empty");
        }
        return;
    }

    [self cancelPendingRequests];

    NSURL *url = [NSURL URLWithString:[SUDDemoAppConfig giLoginURL]];
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = @"POST";
    request.timeoutInterval = 20.0;
    [request setValue:@"application/json; charset=utf-8" forHTTPHeaderField:@"Content-Type"];

    NSDictionary *payload = @{
        @"user_id": userId,
        @"app_id": self.loadConfigModel.appId ?: [SUDDemoAppConfig giAppId],
    };
    request.HTTPBody = [NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];

    __weak typeof(self) weakSelf = self;
    NSURLSessionDataTask *task = [[NSURLSession sharedSession] dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            weakSelf.codeTask = nil;
            if (error) {
                if ([error.domain isEqualToString:NSURLErrorDomain] && error.code == NSURLErrorCancelled) {
                    return;
                }
                if (fail) {
                    fail(error.code, error.localizedDescription);
                }
                return;
            }
            if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
                NSInteger statusCode = ((NSHTTPURLResponse *)response).statusCode;
                if (statusCode < 200 || statusCode >= 300) {
                    if (fail) {
                        fail(statusCode, [NSString stringWithFormat:@"HTTP %ld", (long)statusCode]);
                    }
                    return;
                }
            }
            NSError *jsonError = nil;
            id root = data ? [NSJSONSerialization JSONObjectWithData:data options:0 error:&jsonError] : nil;
            if (jsonError || ![root isKindOfClass:[NSDictionary class]]) {
                if (fail) {
                    fail(-1, @"Invalid login response");
                }
                return;
            }
            NSDictionary *dict = (NSDictionary *)root;
            NSInteger retCode = [dict[@"ret_code"] respondsToSelector:@selector(integerValue)] ? [dict[@"ret_code"] integerValue] : -1;
            NSDictionary *dataDict = [dict[@"data"] isKindOfClass:[NSDictionary class]] ? dict[@"data"] : nil;
            NSString *code = [dataDict[@"code"] isKindOfClass:[NSString class]] ? dataDict[@"code"] : @"";
            if (retCode == 0 && code.length > 0) {
                if (success) {
                    success(code);
                }
            } else {
                NSString *errMsg = [dict[@"ret_msg"] isKindOfClass:[NSString class]] ? dict[@"ret_msg"] : @"getCode failed";
                if (fail) {
                    fail(retCode, errMsg);
                }
            }
        });
    }];
    self.codeTask = task;
    [task resume];
}

- (void)notifyAppCommonSelfInV2:(BOOL)isIn
                      seatIndex:(int)seatIndex
                   isSeatRandom:(BOOL)isSeatRandom
                         teamId:(int)teamId {
    [self.sudFSTAPPDecorator notifyAppComonSelfInV2:isIn
                                          seatIndex:seatIndex
                                       isSeatRandom:isSeatRandom
                                             teamId:teamId];
}

- (void)onGameMGCommonGameState:(id<ISUDFSMStateHandle>)handle model:(MGCommonGameState *)model {
    NSLog(@"GIGameEventHandler onGameMGCommonGameState: %@", @(model.gameState));
}

- (void)onGameLoadingProgress:(int)stage retCode:(int)retCode progress:(int)progress {
    NSLog(@"GIGameEventHandler onGameLoadingProgress stage=%d retCode=%d progress=%d", stage, retCode, progress);
}

#pragma mark - Private

- (UIEdgeInsets)currentSafeAreaInsets {
    UIView *gameView = self.loadConfigModel.gameView;
    if (gameView.window) {
        return gameView.window.safeAreaInsets;
    }
    for (UIScene *scene in UIApplication.sharedApplication.connectedScenes) {
        if ([scene isKindOfClass:[UIWindowScene class]] && scene.activationState == UISceneActivationStateForegroundActive) {
            UIWindowScene *windowScene = (UIWindowScene *)scene;
            for (UIWindow *window in windowScene.windows) {
                if (window.isKeyWindow) {
                    return window.safeAreaInsets;
                }
            }
        }
    }
    return UIEdgeInsetsZero;
}

@end
