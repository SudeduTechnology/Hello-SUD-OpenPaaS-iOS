//
//  SudGameManager.m
//  QuickStart
//
//  Created by kaniel on 2024/1/12.
//  Copyright © 2024 Sud.Tech (https://sud.tech). All rights reserved.
//

#import "SudGameManager.h"

@interface SudGameManager()
/// 游戏事件处理对象
/// Game event handling object
@property(nonatomic, weak)SudGameBaseEventHandler *sudGameEventHandler;
@property(nonatomic, assign)NSUInteger loadGeneration;
@end

@implementation SudGameManager

- (void)dealloc {
    NSLog(@"SudGameManager dealloc");
}

#pragma mark --- public

- (void)registerGameEventHandler:(SudGameBaseEventHandler *)eventHandler {
    self.sudGameEventHandler = eventHandler;
    [self.sudGameEventHandler.sudFSMMGDecorator setEventListener:eventHandler];
}

- (void)loadGame:(nonnull SudGameLoadConfigModel *)configModel
         success:(nullable SudGmSuccessVoidBlock)success
            fail:(nullable SudGmFailedBlock)fail {
    NSAssert(self.sudGameEventHandler, @"Must registerGameEventHandler before!");
    if (!self.sudGameEventHandler) {
        if (fail){
            fail(-1, @"Game event handler is nil");
        }
        return;
    }
    [self destroyGame];
    NSUInteger generation = ++self.loadGeneration;
    [self.sudGameEventHandler setupLoadConfigModel:configModel];
    __weak typeof(self) weakSelf = self;
    [self.sudGameEventHandler onGetCode:configModel.userId success:^(NSString * _Nonnull code) {
        if (!weakSelf || weakSelf.loadGeneration != generation) {
            return;
        }
        NSLog(@"on getCode success");
        [weakSelf initSUDGISDK:configModel code:code generation:generation success:success fail:fail];
    } fail:^(NSInteger errCode, NSString * _Nullable errMsg) {
        if (!weakSelf || weakSelf.loadGeneration != generation) {
            return;
        }
        if (fail) {
            fail(errCode, errMsg);
        }
    }];
}

- (void)destroyGame {
    self.loadGeneration++;
    if (!self.sudGameEventHandler) {
        return;
    }
    [self.sudGameEventHandler.sudFSMMGDecorator clearAllStates];
    [self.sudGameEventHandler.sudFSTAPPDecorator destroyMG];
}

#pragma mark --- private

/// 初始化游戏 SUDGI SDK
- (void)initSUDGISDK:(SudGameLoadConfigModel *)configModel
                code:(NSString *)code
          generation:(NSUInteger)generation
             success:(SudGmSuccessVoidBlock)success
                fail:(SudGmFailedBlock)fail  {
    
    __weak typeof(self) weakSelf = self;
    if (configModel.gameId <= 0) {
        NSLog(@"Game id is empty can not load the game:%@, currentRoomID:%@", @(configModel.gameId), configModel.roomId);
        if (fail) {
            fail(-1, @"game id is empty");
        }
        return;
    }
    NSString *version = [SUDGI getVersion];
    NSString *versionAlis = [SUDGI getVersionAlias];
    NSLog(@"SUDGI:version:%@,versionAlis:%@", version, versionAlis);
    SUDInitSDKParamModel *paramModel = SUDInitSDKParamModel.new;
    paramModel.appId = configModel.appId;
    paramModel.appKey = configModel.appKey;
    paramModel.userId = configModel.userId;
    paramModel.isTestEnv = configModel.isTestEnv;
    [SUDGI initSDK:paramModel listener:^(int retCode, const NSString * _Nonnull retMsg) {
        dispatch_async(dispatch_get_main_queue(), ^{
            if (!weakSelf || weakSelf.loadGeneration != generation) {
                return;
            }
            if (retCode != 0) {
                NSLog(@"ISUDFSMMG:initGameSDKWithAppID init sdk failed :%@(%@)", retMsg, @(retCode));
                if (fail) {
                    fail(retCode, (NSString *)retMsg);
                }
                return;
            }
            NSLog(@"ISUDFSMMG:initGameSDKWithAppID: init sdk successfully");
            [weakSelf loadMG:configModel code:code generation:generation success:success fail:fail];
        });
    }];
}

/// 加载游戏MG
- (void)loadMG:(SudGameLoadConfigModel *)configModel
          code:(NSString *)code
    generation:(NSUInteger)generation
       success:(SudGmSuccessVoidBlock)success
          fail:(SudGmFailedBlock)fail{
    
    if (!self.sudGameEventHandler || self.loadGeneration != generation) {
        return;
    }
    [self.sudGameEventHandler setupLoadConfigModel:configModel];
    [self.sudGameEventHandler.sudFSMMGDecorator clearAllStates];
    [self.sudGameEventHandler.sudFSTAPPDecorator destroyMG];
    NSLog(@"loadMG:userId:%@, gameRoomId:%@, gameId:%@", configModel.userId, configModel.roomId, @(configModel.gameId));
    if (configModel.userId.length == 0 ||
        configModel.roomId.length == 0 ||
        code.length == 0 ||
        configModel.language.length == 0 ||
        configModel.gameId <= 0) {
        
        NSLog(@"loadGame: param has some one empty");
        if (fail) {
            fail(-1, @"At least one parameter is empty.");
        }
        return;
    }
    [self.sudGameEventHandler.sudFSMMGDecorator setCurrentUserId:configModel.userId];
    SUDLoadMGParamModel *paramModel = SUDLoadMGParamModel.new;
    paramModel.userId = configModel.userId;
    paramModel.roomId = configModel.roomId;
    paramModel.code = code;
    paramModel.mgId = (long)configModel.gameId;
    paramModel.language = configModel.language;
    paramModel.gameViewContainer = configModel.gameView;
    paramModel.authorizationSecret = configModel.authorizationSecret;
    id <ISUDFSTAPP> iSudFSTAPP = [SUDGI loadMG:paramModel fsmMG:self.sudGameEventHandler.sudFSMMGDecorator];
    if (!iSudFSTAPP) {
        if (fail){
            fail(-1, @"loadMG error, please check detail from console");
        }
        return;
    }
    [self.sudGameEventHandler.sudFSTAPPDecorator setISUDFSTAPP:iSudFSTAPP];
    if (success) {
        success();
    }
}

@end
