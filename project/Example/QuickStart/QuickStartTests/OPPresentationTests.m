//
//  OPPresentationTests.m
//  QuickStartTests
//

#import <XCTest/XCTest.h>
#import "OPPresentation.h"

@interface OPPresentationTests : XCTestCase
@end

@implementation OPPresentationTests

- (void)testResolveNamePriority {
    SUDOPGameListItem *item = [[SUDOPGameListItem alloc] init];
    item.gameId = @"12345";
    item.gameName = @{
        @"zh-CN": @"中文名",
        @"en": @"English Name",
        @"default": @"Default Name"
    };

    XCTAssertEqualObjects([OPPresentation resolveNameForItem:item languageTag:@"zh-CN"], @"中文名");
    XCTAssertEqualObjects([OPPresentation resolveNameForItem:item languageTag:@"en-US"], @"English Name");
    XCTAssertEqualObjects([OPPresentation resolveNameForItem:item languageTag:@"fr-FR"], @"Default Name");

    SUDOPGameListItem *emptyItem = [[SUDOPGameListItem alloc] init];
    emptyItem.gameId = @"999";
    emptyItem.gameName = @{};
    XCTAssertEqualObjects([OPPresentation resolveNameForItem:emptyItem languageTag:@"en-US"], @"999");
}

- (void)testResolveIconFallback {
    SUDOPGameListItem *item = [[SUDOPGameListItem alloc] init];
    item.gameId = @"1";
    item.gameIcon = @"https://fallback.com/icon.png";
    item.icon = @{@"vi-VN": @"https://vi.com/icon.png"};

    XCTAssertEqualObjects([OPPresentation resolveIconForItem:item languageTag:@"vi-VN"], @"https://vi.com/icon.png");

    item.icon = @{};
    XCTAssertEqualObjects([OPPresentation resolveIconForItem:item languageTag:@"en-US"], @"https://fallback.com/icon.png");
}

@end
