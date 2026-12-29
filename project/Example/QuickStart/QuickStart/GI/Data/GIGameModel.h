//
//  GIGameModel.h
//  QuickStart
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GIGameModel : NSObject

@property (nonatomic, assign) int64_t gameId;
@property (nonatomic, copy) NSString *gameName;
@property (nonatomic, copy) NSString *homeGamePic;
@property (nonatomic, copy) NSString *gamePic;

+ (instancetype)modelWithGameId:(int64_t)gameId
                       gameName:(NSString *)gameName
                    homeGamePic:(NSString *)homeGamePic
                        gamePic:(NSString *)gamePic;

@end

NS_ASSUME_NONNULL_END
