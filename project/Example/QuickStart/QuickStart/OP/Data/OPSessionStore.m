//
//  OPSessionStore.m
//  QuickStart
//

#import "OPSessionStore.h"

static NSString * const kKeyAppToken = @"op_session_v1_app_token";
static NSString * const kKeyExpiresAt = @"op_session_v1_expires_at_epoch_ms";
static NSString * const kKeyUid = @"op_session_v1_uid";
static NSString * const kKeyNickname = @"op_session_v1_nickname";
static NSString * const kKeyAvatarUrl = @"op_session_v1_avatar_url";
static NSString * const kKeyCasdoorBound = @"op_session_v1_casdoor_bound";
static NSString * const kKeyIdempotencyKey = @"op_session_v1_login_idempotency_key";

@interface OPSessionStore ()
@property (nonatomic, strong) NSUserDefaults *defaults;
@end

@implementation OPSessionStore

+ (instancetype)sharedStore {
    static OPSessionStore *store = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        store = [[OPSessionStore alloc] initWithUserDefaults:[NSUserDefaults standardUserDefaults]];
    });
    return store;
}

- (instancetype)initWithUserDefaults:(NSUserDefaults *)userDefaults {
    self = [super init];
    if (self) {
        _defaults = userDefaults ?: [NSUserDefaults standardUserDefaults];
    }
    return self;
}

- (long long)currentEpochMs {
    return (long long)([[NSDate date] timeIntervalSince1970] * 1000.0);
}

- (nullable OPSession *)getValidSession {
    return [self getValidSessionAtEpochMs:[self currentEpochMs]];
}

- (nullable OPSession *)getValidSessionAtEpochMs:(long long)nowEpochMs {
    OPSession *session = [self readSession];
    return (session && [session isValidAtEpochMs:nowEpochMs]) ? session : nil;
}

- (nullable OPSession *)readSession {
    NSString *appToken = [self.defaults stringForKey:kKeyAppToken];
    NSNumber *expiresAtObj = [self.defaults objectForKey:kKeyExpiresAt];
    NSNumber *uidObj = [self.defaults objectForKey:kKeyUid];
    if (appToken.length == 0 || !expiresAtObj || !uidObj) {
        return nil;
    }
    long long expiresAt = [expiresAtObj longLongValue];
    long long uid = [uidObj longLongValue];
    NSString *nickname = [self.defaults stringForKey:kKeyNickname] ?: @"";
    NSString *avatarUrl = [self.defaults stringForKey:kKeyAvatarUrl] ?: @"";
    BOOL casdoorBound = [self.defaults boolForKey:kKeyCasdoorBound];

    OPSession *session = [[OPSession alloc] initWithAppToken:appToken
                                            expiresAtEpochMs:expiresAt
                                                         uid:uid
                                                    nickname:nickname
                                                   avatarUrl:avatarUrl
                                                casdoorBound:casdoorBound];
    return [session isValidAtEpochMs:0] ? session : nil;
}

- (BOOL)saveSession:(nullable OPSession *)session {
    return [self saveSession:session nowEpochMs:[self currentEpochMs]];
}

- (BOOL)saveSession:(nullable OPSession *)session nowEpochMs:(long long)nowEpochMs {
    if (!session || ![session isValidAtEpochMs:nowEpochMs]) {
        return NO;
    }
    [self.defaults setObject:session.appToken forKey:kKeyAppToken];
    [self.defaults setObject:@(session.expiresAtEpochMs) forKey:kKeyExpiresAt];
    [self.defaults setObject:@(session.uid) forKey:kKeyUid];
    [self.defaults setObject:(session.nickname ?: @"") forKey:kKeyNickname];
    [self.defaults setObject:(session.avatarUrl ?: @"") forKey:kKeyAvatarUrl];
    [self.defaults setBool:session.casdoorBound forKey:kKeyCasdoorBound];
    return [self.defaults synchronize];
}

- (void)clearSession {
    [self.defaults removeObjectForKey:kKeyAppToken];
    [self.defaults removeObjectForKey:kKeyExpiresAt];
    [self.defaults removeObjectForKey:kKeyUid];
    [self.defaults removeObjectForKey:kKeyNickname];
    [self.defaults removeObjectForKey:kKeyAvatarUrl];
    [self.defaults removeObjectForKey:kKeyCasdoorBound];
    [self.defaults synchronize];
}

- (nullable NSString *)getOrCreateIdempotencyKey {
    NSString *existing = [self.defaults stringForKey:kKeyIdempotencyKey];
    if (existing.length >= 8) {
        return existing;
    }
    NSString *generated = [[NSUUID UUID] UUIDString];
    [self.defaults setObject:generated forKey:kKeyIdempotencyKey];
    [self.defaults synchronize];
    return generated;
}

@end
