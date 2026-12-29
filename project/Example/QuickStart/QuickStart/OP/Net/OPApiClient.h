//
//  OPApiClient.h
//  QuickStart
//

#import <Foundation/Foundation.h>
#import "OPSession.h"
#import "OPSessionStore.h"

NS_ASSUME_NONNULL_BEGIN

@interface OPLoginResponse : NSObject
@property (nonatomic, copy) NSString *appToken;
@property (nonatomic, assign) long long appTokenExpiresIn;
@property (nonatomic, assign) long long uid;
@property (nonatomic, copy) NSString *nickname;
@property (nonatomic, copy) NSString *avatarUrl;
@property (nonatomic, assign) BOOL casdoorBound;
@end

@interface OPUserSignatureResponse : NSObject
@property (nonatomic, copy) NSString *appId;
@property (nonatomic, assign) long long uid;
@property (nonatomic, copy) NSString *nickname;
@property (nonatomic, copy) NSString *avatarUrl;
@property (nonatomic, copy) NSString *userSignature;
@property (nonatomic, copy) NSString *expiresAt;
@end

typedef void(^OPSessionCompletion)(OPSession * _Nullable session, NSInteger errorCode, NSString * _Nullable errorMessage);
typedef void(^OPUserSignatureCompletion)(OPUserSignatureResponse * _Nullable response, NSInteger errorCode, NSString * _Nullable errorMessage);

@interface OPApiClient : NSObject

@property (nonatomic, strong, readonly) OPSessionStore *sessionStore;

- (instancetype)initWithSessionStore:(OPSessionStore *)sessionStore
                             baseURL:(NSString *)baseURL
                               appId:(NSString *)appId
                             session:(nullable NSURLSession *)urlSession NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithSessionStore:(OPSessionStore *)sessionStore;
- (instancetype)init;

- (void)ensureSessionWithCompletion:(OPSessionCompletion)completion;
- (void)requestUserSignatureWithCompletion:(OPUserSignatureCompletion)completion;
- (void)cancelAll;

#pragma mark - Pure parsing helpers (unit-tested)
+ (nullable NSData *)buildLoginRequestBodyWithAppId:(NSString *)appId;
+ (nullable OPLoginResponse *)parseLoginResponseData:(NSData *)data error:(NSError * _Nullable * _Nullable)error;
+ (nullable OPUserSignatureResponse *)parseUserSignatureResponseData:(NSData *)data error:(NSError * _Nullable * _Nullable)error;

@end

NS_ASSUME_NONNULL_END
