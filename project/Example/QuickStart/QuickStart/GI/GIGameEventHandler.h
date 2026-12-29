//
//  GIGameEventHandler.h
//  QuickStart
//

#import <Foundation/Foundation.h>
#import <SUDGIWrapper/SUDGIWrapper.h>

NS_ASSUME_NONNULL_BEGIN

@interface GIGameEventHandler : SudGameBaseEventHandler

/// Demo user ID generated once per app launch.
+ (NSString *)demoUserId;

/// Cancel any in-flight login code request.
- (void)cancelPendingRequests;

/// Demonstration of sending APP -> MG state (join game).
- (void)notifyAppCommonSelfInV2:(BOOL)isIn
                      seatIndex:(int)seatIndex
                   isSeatRandom:(BOOL)isSeatRandom
                         teamId:(int)teamId;

@end

NS_ASSUME_NONNULL_END
