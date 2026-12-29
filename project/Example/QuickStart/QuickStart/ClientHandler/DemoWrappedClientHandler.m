//
//  DemoWrappedClientHandler.m
//  QuickStart
//

#import "DemoWrappedClientHandler.h"
#import <MJExtension/MJExtension.h>

@interface DemoWrappedClientHandler ()
@property (nonatomic, strong) OPSessionStore *sessionStore;
@end

@implementation DemoWrappedClientHandler

- (instancetype)init {
    return [self initWithSessionStore:[OPSessionStore sharedStore]];
}

- (instancetype)initWithSessionStore:(OPSessionStore *)sessionStore {
    self = [super init];
    if (self) {
        _sessionStore = sessionStore ?: [OPSessionStore sharedStore];
    }
    return self;
}

- (void)onGetLegacyUserIdentity:(id<SUDOPStateHandle>)stateHandle dataJson:(NSString *)dataJson {
    OPSession *session = [self.sessionStore readSession];
    NSString *identity = session ? [NSString stringWithFormat:@"%lld", session.uid] : @"";
    NSDictionary *data = @{@"legacy_user_identity": identity};
    [stateHandle success:[data mj_JSONString]];
}

- (void)onGetUserInfo:(id<SUDOPStateHandle>)stateHandle dataJson:(NSString *)dataJson {
    OPSession *session = [self.sessionStore readSession];
    if (!session) {
        NSError *error = [NSError errorWithDomain:@"OPWrappedClient"
                                             code:-1
                                         userInfo:@{NSLocalizedDescriptionKey: @"User session is unavailable"}];
        [stateHandle failure:error];
        return;
    }
    NSDictionary *data = @{
        @"nickname": session.nickname ?: @"",
        @"avatar": session.avatarUrl ?: @"",
    };
    [stateHandle success:[data mj_JSONString]];
}

- (void)onGetUserProfile:(id<SUDOPStateHandle>)stateHandle dataJson:(NSString *)dataJson {
    NSError *error = [NSError errorWithDomain:@"OPWrappedClient"
                                         code:-1
                                     userInfo:@{NSLocalizedDescriptionKey: @"User profile decryption is not supported"}];
    [stateHandle failure:error];
}

- (void)requestPayment:(id<SUDOPStateHandle>)stateHandle options:(SUDOPRequestPaymentOptions *)options {
    NSError *error = [NSError errorWithDomain:@"OPWrappedClient"
                                         code:-1
                                     userInfo:@{NSLocalizedDescriptionKey: @"Payment is not supported"}];
    [stateHandle failure:error];
}

- (NSDictionary *)getAppBaseInfo {
    NSString *version = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.0";
    return @{@"version": version};
}

- (nonnull SUDOPMenuButtonBoundingClientRect *)getMenuButtonBoundingClientRect {
    CGRect capsuleViewRect = CGRectZero;
    if (self.boundRectBlock) {
        capsuleViewRect = self.boundRectBlock();
    }
    SUDOPMenuButtonBoundingClientRect *rect = [[SUDOPMenuButtonBoundingClientRect alloc] init];
    rect.width = CGRectGetWidth(capsuleViewRect);
    rect.height = CGRectGetHeight(capsuleViewRect);
    rect.top = CGRectGetMinY(capsuleViewRect);
    rect.left = CGRectGetMinX(capsuleViewRect);
    rect.right = CGRectGetMaxX(capsuleViewRect);
    rect.bottom = CGRectGetMaxY(capsuleViewRect);
    return rect;
}

@end
