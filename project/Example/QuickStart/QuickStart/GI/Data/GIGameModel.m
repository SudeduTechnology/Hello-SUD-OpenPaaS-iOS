//
//  GIGameModel.m
//  QuickStart
//

#import "GIGameModel.h"

@implementation GIGameModel

+ (instancetype)modelWithGameId:(int64_t)gameId
                       gameName:(NSString *)gameName
                    homeGamePic:(NSString *)homeGamePic
                        gamePic:(NSString *)gamePic {
    GIGameModel *model = [[GIGameModel alloc] init];
    model.gameId = gameId;
    model.gameName = gameName ?: @"";
    model.homeGamePic = homeGamePic ?: @"";
    model.gamePic = gamePic ?: @"";
    return model;
}

@end
