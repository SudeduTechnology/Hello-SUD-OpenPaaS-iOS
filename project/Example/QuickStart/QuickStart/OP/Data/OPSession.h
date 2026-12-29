//
//  OPSession.h
//  QuickStart
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface OPSession : NSObject

@property (nonatomic, copy, readonly) NSString *appToken;
@property (nonatomic, assign, readonly) long long expiresAtEpochMs;
@property (nonatomic, assign, readonly) long long uid;
@property (nonatomic, copy, readonly) NSString *nickname;
@property (nonatomic, copy, readonly) NSString *avatarUrl;
@property (nonatomic, assign, readonly) BOOL casdoorBound;

- (instancetype)initWithAppToken:(NSString *)appToken
                expiresAtEpochMs:(long long)expiresAtEpochMs
                             uid:(long long)uid
                        nickname:(NSString *)nickname
                       avatarUrl:(NSString *)avatarUrl
                    casdoorBound:(BOOL)casdoorBound NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (BOOL)isValidAtEpochMs:(long long)nowEpochMs;

@end

NS_ASSUME_NONNULL_END
