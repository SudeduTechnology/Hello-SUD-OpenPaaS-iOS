//
//  DemoWrappedClientHandler.h
//  QuickStart
//

#import <Foundation/Foundation.h>
#import <SUDOPWrappedClientKit/SUDOPWCKDefaultWrappedClient.h>
#import "OPSessionStore.h"

NS_ASSUME_NONNULL_BEGIN

@interface DemoWrappedClientHandler : SUDOPWCKDefaultWrappedClient

/// Callback returning the capsule button bounding rect in the host view coordinate space.
@property (nonatomic, copy, nullable) CGRect (^boundRectBlock)(void);

- (instancetype)initWithSessionStore:(OPSessionStore *)sessionStore;

@end

NS_ASSUME_NONNULL_END
