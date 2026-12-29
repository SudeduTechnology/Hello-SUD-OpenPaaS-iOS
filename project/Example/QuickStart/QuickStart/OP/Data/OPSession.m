//
//  OPSession.m
//  QuickStart
//

#import "OPSession.h"

@implementation OPSession

- (instancetype)initWithAppToken:(NSString *)appToken
                expiresAtEpochMs:(long long)expiresAtEpochMs
                             uid:(long long)uid
                        nickname:(NSString *)nickname
                       avatarUrl:(NSString *)avatarUrl
                    casdoorBound:(BOOL)casdoorBound {
    self = [super init];
    if (self) {
        _appToken = [appToken copy] ?: @"";
        _expiresAtEpochMs = expiresAtEpochMs;
        _uid = uid;
        _nickname = [nickname copy] ?: @"";
        _avatarUrl = [avatarUrl copy] ?: @"";
        _casdoorBound = casdoorBound;
    }
    return self;
}

- (BOOL)isValidAtEpochMs:(long long)nowEpochMs {
    NSString *trimmed = [self.appToken stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    return trimmed.length > 0 && self.uid > 0 && self.expiresAtEpochMs > nowEpochMs;
}

@end
