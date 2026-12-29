//
//  SUDDemoLanguageManagerTests.m
//  QuickStartTests
//

#import <XCTest/XCTest.h>
#import "SUDDemoLanguageManager.h"

@interface SUDDemoLanguageManagerTests : XCTestCase
@property (nonatomic, copy) NSString *suiteName;
@property (nonatomic, strong) NSUserDefaults *defaults;
@property (nonatomic, strong) SUDDemoLanguageManager *manager;
@end

@implementation SUDDemoLanguageManagerTests

- (void)setUp {
    [super setUp];
    self.suiteName = [NSString stringWithFormat:@"SUDDemoLanguageManagerTests.%@", NSUUID.UUID.UUIDString];
    self.defaults = [[NSUserDefaults alloc] initWithSuiteName:self.suiteName];
    self.manager = [[SUDDemoLanguageManager alloc] initWithUserDefaults:self.defaults bundle:[NSBundle mainBundle]];
}

- (void)tearDown {
    [self.defaults removePersistentDomainForName:self.suiteName];
    [super tearDown];
}

- (void)testBuiltInLanguageSelectionAndLocalization {
    XCTAssertEqual([self.manager selectedIndex], 0);

    // Select zh-CN (index 1)
    [self.manager selectLanguageAtIndex:1];
    XCTAssertEqual([self.manager selectedIndex], 1);
    XCTAssertEqualObjects([self.manager currentSDKLanguageTag], @"zh-CN");
    XCTAssertEqualObjects([self.manager localizedStringForKey:@"main_op"], @"OpenPaaS 游戏");

    // Select en (index 2)
    [self.manager selectLanguageAtIndex:2];
    XCTAssertEqual([self.manager selectedIndex], 2);
    XCTAssertEqualObjects([self.manager currentSDKLanguageTag], @"en-US");
    XCTAssertEqualObjects([self.manager localizedStringForKey:@"main_op"], @"OpenPaaS Game");
}

- (void)testCustomLanguageTagValidation {
    NSError *err = nil;
    XCTAssertFalse([self.manager selectCustomLanguage:@"" error:&err]);
    XCTAssertEqual(err.code, SUDDemoLanguageErrorEmpty);

    err = nil;
    XCTAssertFalse([self.manager selectCustomLanguage:@"invalid tag!" error:&err]);
    XCTAssertEqual(err.code, SUDDemoLanguageErrorInvalid);

    err = nil;
    XCTAssertTrue([self.manager selectCustomLanguage:@"vi-VN" error:&err]);
    XCTAssertNil(err);
    XCTAssertEqual([self.manager selectedIndex], -1);
    XCTAssertEqualObjects([self.manager customLanguageTag], @"vi-VN");
    XCTAssertEqualObjects([self.manager selectedDisplayLabel], @"vi-VN");
    XCTAssertEqualObjects([self.manager currentSDKLanguageTag], @"vi-VN");
}

- (void)testNormalizedSDKLanguageTags {
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"zh"], @"zh-CN");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"zh-Hans"], @"zh-CN");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"zh-Hant"], @"zh-TW");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"en"], @"en-US");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"in"], @"id-ID");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"id"], @"id-ID");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"vi"], @"vi-VN");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"th"], @"th-TH");
    XCTAssertEqualObjects([SUDDemoLanguageManager normalizedSDKLanguageTagFromIdentifier:@"pt-BR"], @"pt-BR");
}

@end
