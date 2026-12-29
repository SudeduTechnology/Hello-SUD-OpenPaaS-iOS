//
//  OPSessionStore.h
//  QuickStart
//

#import <Foundation/Foundation.h>
#import "OPSession.h"

NS_ASSUME_NONNULL_BEGIN

@interface OPSessionStore : NSObject

+ (instancetype)sharedStore;
- (instancetype)initWithUserDefaults:(NSUserDefaults *)userDefaults NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

- (nullable OPSession *)getValidSession;
- (nullable OPSession *)getValidSessionAtEpochMs:(long long)nowEpochMs;
- (nullable OPSession *)readSession;
- (BOOL)saveSession:(nullable OPSession *)session;
- (BOOL)saveSession:(nullable OPSession *)session nowEpochMs:(long long)nowEpochMs;
- (void)clearSession;
- (nullable NSString *)getOrCreateIdempotencyKey;

@end

NS_ASSUME_NONNULL_END
