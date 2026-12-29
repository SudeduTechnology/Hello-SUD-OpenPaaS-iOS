//
//  SUDDemoAppConfig.m
//  QuickStart
//

#import "SUDDemoAppConfig.h"

@implementation SUDDemoAppConfig

#pragma mark - OpenPaaS Configuration

+ (NSString *)opAppId {
    return @"2134486389889302530";
}

+ (NSString *)opAppKey {
    return @"dUyMiJncQDrnOKAnzwtWL4El6mdExbB1";
}

+ (NSString *)opSelectionId {
    return @"2136029811167068162";
}

+ (NSString *)opAppBaseURL {
    return @"https://app.sudedu.com:17888";
}

#pragma mark - GI QuickStart Configuration

+ (NSString *)giAppId {
    return @"1461564080052506636";
}

+ (NSString *)giAppKey {
    return @"03pNxK2lEXsKiiwrBQ9GbH541Fk2Sfnc";
}

+ (NSString *)giLoginURL {
    return @"https://prod-hellosud-base.s00.tech/login/v3";
}

+ (BOOL)giGameIsTestEnv {
    return NO;
}

+ (NSString *)giDefaultRoomId {
    return @"10000";
}

@end
