//
//  OPApiClient.m
//  QuickStart
//

#import "OPApiClient.h"
#import "SUDDemoAppConfig.h"

@implementation OPLoginResponse
@end

@implementation OPUserSignatureResponse
@end

@interface OPApiClient ()
@property (nonatomic, strong, readwrite) OPSessionStore *sessionStore;
@property (nonatomic, copy) NSString *baseURLString;
@property (nonatomic, copy) NSString *appId;
@property (nonatomic, strong) NSURLSession *urlSession;
@property (nonatomic, strong) NSMutableSet<NSURLSessionDataTask *> *activeTasks;
@end

@implementation OPApiClient

- (instancetype)init {
    return [self initWithSessionStore:[OPSessionStore sharedStore]];
}

- (instancetype)initWithSessionStore:(OPSessionStore *)sessionStore {
    return [self initWithSessionStore:sessionStore
                              baseURL:[SUDDemoAppConfig opAppBaseURL]
                                appId:[SUDDemoAppConfig opAppId]
                              session:nil];
}

- (instancetype)initWithSessionStore:(OPSessionStore *)sessionStore
                             baseURL:(NSString *)baseURL
                               appId:(NSString *)appId
                             session:(nullable NSURLSession *)urlSession {
    self = [super init];
    if (self) {
        _sessionStore = sessionStore ?: [OPSessionStore sharedStore];
        _baseURLString = [baseURL copy] ?: @"";
        _appId = [appId copy] ?: @"";
        if (urlSession) {
            _urlSession = urlSession;
        } else {
            NSURLSessionConfiguration *cfg = [NSURLSessionConfiguration defaultSessionConfiguration];
            cfg.timeoutIntervalForRequest = 20.0;
            cfg.timeoutIntervalForResource = 30.0;
            _urlSession = [NSURLSession sessionWithConfiguration:cfg];
        }
        _activeTasks = [NSMutableSet set];
    }
    return self;
}

- (void)ensureSessionWithCompletion:(OPSessionCompletion)completion {
    OPSession *session = [self.sessionStore getValidSession];
    if (session) {
        [self postSessionSuccess:completion session:session];
        return;
    }
    [self loginAnonymousWithCompletion:completion];
}

- (void)requestUserSignatureWithCompletion:(OPUserSignatureCompletion)completion {
    __weak typeof(self) weakSelf = self;
    [self ensureSessionWithCompletion:^(OPSession * _Nullable session, NSInteger errorCode, NSString * _Nullable errorMessage) {
        if (!session) {
            if (completion) {
                completion(nil, errorCode, errorMessage);
            }
            return;
        }
        [weakSelf requestUserSignatureWithSession:session alreadyRecovered:NO completion:completion];
    }];
}

- (void)cancelAll {
    @synchronized (self.activeTasks) {
        for (NSURLSessionDataTask *task in self.activeTasks) {
            [task cancel];
        }
        [self.activeTasks removeAllObjects];
    }
}

#pragma mark - Private Requests

- (void)loginAnonymousWithCompletion:(OPSessionCompletion)completion {
    NSString *idempotencyKey = [self.sessionStore getOrCreateIdempotencyKey];
    if (idempotencyKey.length == 0) {
        [self postSessionFailure:completion code:-1 message:@"Unable to persist login request identity"];
        return;
    }
    NSURL *url = [self buildURLWithPath:@"/api/auth/login"];
    if (!url) {
        [self postSessionFailure:completion code:-1 message:@"Invalid Game server address"];
        return;
    }
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = @"POST";
    [request setValue:@"application/json; charset=utf-8" forHTTPHeaderField:@"Content-Type"];
    [request setValue:idempotencyKey forHTTPHeaderField:@"Idempotency-Key"];
    request.HTTPBody = [self.class buildLoginRequestBodyWithAppId:self.appId];

    __weak typeof(self) weakSelf = self;
    [self enqueueRequest:request completion:^(NSInteger statusCode, NSData * _Nullable data, NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self) {
            return;
        }
        if (error) {
            [self postSessionFailure:completion code:-1 message:@"Login request failed"];
            return;
        }
        if (statusCode < 200 || statusCode >= 300) {
            [self postSessionFailure:completion
                                code:statusCode
                             message:[NSString stringWithFormat:@"Login failed with HTTP %ld", (long)statusCode]];
            return;
        }
        NSError *parseError = nil;
        OPLoginResponse *resp = [self.class parseLoginResponseData:data ?: [NSData data] error:&parseError];
        if (!resp || parseError) {
            [self postSessionFailure:completion code:-1 message:@"Invalid login response"];
            return;
        }
        long long expiresAt = [self safeExpiresAtEpochMsFromSeconds:resp.appTokenExpiresIn];
        OPSession *session = [[OPSession alloc] initWithAppToken:resp.appToken
                                                expiresAtEpochMs:expiresAt
                                                             uid:resp.uid
                                                        nickname:resp.nickname
                                                       avatarUrl:resp.avatarUrl
                                                    casdoorBound:resp.casdoorBound];
        if (![self.sessionStore saveSession:session]) {
            [self postSessionFailure:completion code:-1 message:@"Unable to save login session"];
            return;
        }
        [self postSessionSuccess:completion session:session];
    }];
}

- (void)requestUserSignatureWithSession:(OPSession *)session
                       alreadyRecovered:(BOOL)alreadyRecovered
                             completion:(OPUserSignatureCompletion)completion {
    NSURL *url = [self buildURLWithPath:@"/api/openpaas/user-signature"];
    if (!url) {
        [self postSignatureFailure:completion code:-1 message:@"Invalid Game server address"];
        return;
    }
    NSMutableURLRequest *request = [NSMutableURLRequest requestWithURL:url];
    request.HTTPMethod = @"POST";
    [request setValue:@"application/json; charset=utf-8" forHTTPHeaderField:@"Content-Type"];
    [request setValue:[NSString stringWithFormat:@"Bearer %@", session.appToken] forHTTPHeaderField:@"Authorization"];
    request.HTTPBody = [@"{}" dataUsingEncoding:NSUTF8StringEncoding];

    __weak typeof(self) weakSelf = self;
    [self enqueueRequest:request completion:^(NSInteger statusCode, NSData * _Nullable data, NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self) {
            return;
        }
        if (error) {
            [self postSignatureFailure:completion code:-1 message:@"User signature request failed"];
            return;
        }
        if (statusCode == 401 && !alreadyRecovered) {
            [self.sessionStore clearSession];
            [self loginAnonymousWithCompletion:^(OPSession * _Nullable recoveredSession, NSInteger errCode, NSString * _Nullable errMsg) {
                if (!recoveredSession) {
                    if (completion) {
                        completion(nil, errCode, errMsg);
                    }
                    return;
                }
                [self requestUserSignatureWithSession:recoveredSession alreadyRecovered:YES completion:completion];
            }];
            return;
        }
        if (statusCode < 200 || statusCode >= 300) {
            [self postSignatureFailure:completion
                                  code:statusCode
                               message:[NSString stringWithFormat:@"User signature failed with HTTP %ld", (long)statusCode]];
            return;
        }
        NSError *parseError = nil;
        OPUserSignatureResponse *resp = [self.class parseUserSignatureResponseData:data ?: [NSData data] error:&parseError];
        if (!resp || parseError) {
            [self postSignatureFailure:completion code:-1 message:@"Invalid user signature response"];
            return;
        }
        NSString *trimmedSig = [resp.userSignature stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
        if (![self.appId isEqualToString:resp.appId] || session.uid != resp.uid || trimmedSig.length == 0) {
            [self postSignatureFailure:completion code:-1 message:@"User signature identity mismatch"];
            return;
        }
        [self postSignatureSuccess:completion response:resp];
    }];
}

- (void)enqueueRequest:(NSURLRequest *)request
            completion:(void (^)(NSInteger statusCode, NSData * _Nullable data, NSError * _Nullable error))completion {
    __block NSURLSessionDataTask *task = nil;
    __weak typeof(self) weakSelf = self;
    task = [self.urlSession dataTaskWithRequest:request completionHandler:^(NSData * _Nullable data, NSURLResponse * _Nullable response, NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (self && task) {
            @synchronized (self.activeTasks) {
                [self.activeTasks removeObject:task];
            }
        }
        if (error && [error.domain isEqualToString:NSURLErrorDomain] && error.code == NSURLErrorCancelled) {
            return;
        }
        NSInteger statusCode = 0;
        if ([response isKindOfClass:[NSHTTPURLResponse class]]) {
            statusCode = ((NSHTTPURLResponse *)response).statusCode;
        }
        if (completion) {
            completion(statusCode, data, error);
        }
    }];
    @synchronized (self.activeTasks) {
        [self.activeTasks addObject:task];
    }
    [task resume];
}

#pragma mark - Parsing Helpers

+ (nullable NSData *)buildLoginRequestBodyWithAppId:(NSString *)appId {
    NSDictionary *payload = @{@"appId": appId ?: @""};
    return [NSJSONSerialization dataWithJSONObject:payload options:0 error:nil];
}

+ (nullable OPLoginResponse *)parseLoginResponseData:(NSData *)data error:(NSError * _Nullable * _Nullable)error {
    if (data.length == 0) {
        if (error) {
            *error = [NSError errorWithDomain:@"OPApiClient" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Empty login response"}];
        }
        return nil;
    }
    id obj = [NSJSONSerialization JSONObjectWithData:data options:0 error:error];
    if (![obj isKindOfClass:[NSDictionary class]]) {
        if (error && !*error) {
            *error = [NSError errorWithDomain:@"OPApiClient" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Invalid JSON"}];
        }
        return nil;
    }
    NSDictionary *dict = (NSDictionary *)obj;
    NSString *appToken = [dict[@"appToken"] isKindOfClass:[NSString class]] ? dict[@"appToken"] : nil;
    NSString *trimmedToken = [appToken stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    long long expiresIn = [dict[@"appTokenExpiresIn"] respondsToSelector:@selector(longLongValue)] ? [dict[@"appTokenExpiresIn"] longLongValue] : 0;
    long long uid = [dict[@"uid"] respondsToSelector:@selector(longLongValue)] ? [dict[@"uid"] longLongValue] : 0;
    NSString *nickname = [dict[@"nickname"] isKindOfClass:[NSString class]] ? dict[@"nickname"] : nil;
    NSString *avatarUrl = [dict[@"avatarUrl"] isKindOfClass:[NSString class]] ? dict[@"avatarUrl"] : @"";
    BOOL casdoorBound = [dict[@"casdoorBound"] respondsToSelector:@selector(boolValue)] ? [dict[@"casdoorBound"] boolValue] : NO;

    if (trimmedToken.length == 0 || expiresIn <= 0 || uid <= 0 || !nickname) {
        if (error) {
            *error = [NSError errorWithDomain:@"OPApiClient" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Missing login fields"}];
        }
        return nil;
    }

    OPLoginResponse *resp = [[OPLoginResponse alloc] init];
    resp.appToken = appToken;
    resp.appTokenExpiresIn = expiresIn;
    resp.uid = uid;
    resp.nickname = nickname;
    resp.avatarUrl = avatarUrl ?: @"";
    resp.casdoorBound = casdoorBound;
    return resp;
}

+ (nullable OPUserSignatureResponse *)parseUserSignatureResponseData:(NSData *)data error:(NSError * _Nullable * _Nullable)error {
    if (data.length == 0) {
        if (error) {
            *error = [NSError errorWithDomain:@"OPApiClient" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Empty user signature response"}];
        }
        return nil;
    }
    id obj = [NSJSONSerialization JSONObjectWithData:data options:0 error:error];
    if (![obj isKindOfClass:[NSDictionary class]]) {
        if (error && !*error) {
            *error = [NSError errorWithDomain:@"OPApiClient" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Invalid JSON"}];
        }
        return nil;
    }
    NSDictionary *dict = (NSDictionary *)obj;
    NSDictionary *user = [dict[@"user"] isKindOfClass:[NSDictionary class]] ? dict[@"user"] : nil;
    if (!user) {
        if (error) {
            *error = [NSError errorWithDomain:@"OPApiClient" code:-1 userInfo:@{NSLocalizedDescriptionKey: @"Missing user signature fields"}];
        }
        return nil;
    }
    OPUserSignatureResponse *resp = [[OPUserSignatureResponse alloc] init];
    resp.appId = [dict[@"appId"] isKindOfClass:[NSString class]] ? dict[@"appId"] : @"";
    resp.uid = [user[@"id"] respondsToSelector:@selector(longLongValue)] ? [user[@"id"] longLongValue] : 0;
    resp.nickname = [user[@"name"] isKindOfClass:[NSString class]] ? user[@"name"] : @"";
    resp.avatarUrl = [user[@"avatar"] isKindOfClass:[NSString class]] ? user[@"avatar"] : @"";
    resp.userSignature = [dict[@"userSignature"] isKindOfClass:[NSString class]] ? dict[@"userSignature"] : @"";
    resp.expiresAt = [dict[@"expiresAt"] isKindOfClass:[NSString class]] ? dict[@"expiresAt"] : @"";
    return resp;
}

#pragma mark - Helpers

- (long long)safeExpiresAtEpochMsFromSeconds:(long long)expiresInSeconds {
    long long now = (long long)([[NSDate date] timeIntervalSince1970] * 1000.0);
    long long maxSeconds = (LLONG_MAX - now) / 1000LL;
    long long clamped = MIN(MAX(expiresInSeconds, 0LL), maxSeconds);
    return now + clamped * 1000LL;
}

- (nullable NSURL *)buildURLWithPath:(NSString *)path {
    NSString *base = [self.baseURLString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    while ([base hasSuffix:@"/"]) {
        base = [base substringToIndex:base.length - 1];
    }
    if (![base hasPrefix:@"https://"] && ![base hasPrefix:@"http://"]) {
        return nil;
    }
    return [NSURL URLWithString:[base stringByAppendingString:path ?: @""]];
}

- (void)postSessionSuccess:(OPSessionCompletion)completion session:(OPSession *)session {
    if (!completion) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(session, 0, nil);
    });
}

- (void)postSessionFailure:(OPSessionCompletion)completion code:(NSInteger)code message:(NSString *)message {
    if (!completion) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(nil, code, message);
    });
}

- (void)postSignatureSuccess:(OPUserSignatureCompletion)completion response:(OPUserSignatureResponse *)response {
    if (!completion) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(response, 0, nil);
    });
}

- (void)postSignatureFailure:(OPUserSignatureCompletion)completion code:(NSInteger)code message:(NSString *)message {
    if (!completion) return;
    dispatch_async(dispatch_get_main_queue(), ^{
        completion(nil, code, message);
    });
}

@end
