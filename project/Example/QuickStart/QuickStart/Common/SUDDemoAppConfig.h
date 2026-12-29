//
//  SUDDemoAppConfig.h
//  QuickStart
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

/// Application configuration matching Hello-SUD-OpenPaaS-Android AppConfig.
@interface SUDDemoAppConfig : NSObject

#pragma mark - OpenPaaS Configuration
+ (NSString *)opAppId;
+ (NSString *)opAppKey;
+ (NSString *)opSelectionId;
+ (NSString *)opAppBaseURL;

#pragma mark - GI QuickStart Configuration (Independent from OpenPaaS)
+ (NSString *)giAppId;
+ (NSString *)giAppKey;
+ (NSString *)giLoginURL;
+ (BOOL)giGameIsTestEnv;
+ (NSString *)giDefaultRoomId;

@end

NS_ASSUME_NONNULL_END
