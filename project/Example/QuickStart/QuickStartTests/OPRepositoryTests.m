//
//  OPRepositoryTests.m
//  QuickStartTests
//

#import <XCTest/XCTest.h>
#import "OPRepository.h"

@interface FakeOPGameListGateway : NSObject <OPGameListGateway>
@property (nonatomic, copy) void (^handler)(NSString *selectionId, SUDOPGameListOptions *options, OPGameListGatewayCompletion completion);
@end

@implementation FakeOPGameListGateway
- (void)loadWithSelectionId:(NSString *)selectionId
                    options:(SUDOPGameListOptions *)options
                 completion:(OPGameListGatewayCompletion)completion {
    if (self.handler) {
        self.handler(selectionId, options, completion);
    }
}
@end

@interface OPRepositoryTests : XCTestCase
@end

@implementation OPRepositoryTests

- (SUDOPGameListItem *)makeItem:(NSString *)gameId {
    SUDOPGameListItem *item = [[SUDOPGameListItem alloc] init];
    item.gameId = gameId;
    item.gameName = @{@"default": gameId};
    return item;
}

- (void)testPaginatesAndDeduplicatesGames {
    FakeOPGameListGateway *gateway = [[FakeOPGameListGateway alloc] init];
    NSMutableArray<NSNumber *> *requestedPages = [NSMutableArray array];
    gateway.handler = ^(NSString *selectionId, SUDOPGameListOptions *options, OPGameListGatewayCompletion completion) {
        XCTAssertEqualObjects(selectionId, @"sel-1");
        XCTAssertEqualObjects(options.language, @"zh-CN");
        [requestedPages addObject:@(options.pageNo)];
        SUDOPGameListResult *res = [[SUDOPGameListResult alloc] init];
        res.pageNo = options.pageNo;
        res.pageSize = options.pageSize;
        res.total = 3;
        if (options.pageNo == 0) {
            res.records = @[[self makeItem:@"g1"], [self makeItem:@"g2"]];
        } else {
            res.records = @[[self makeItem:@"g2"], [self makeItem:@"g3"]];
        }
        completion(res, nil);
    };

    OPRepository *repo = [[OPRepository alloc] initWithGateway:gateway];
    XCTestExpectation *exp = [self expectationWithDescription:@"paginate"];
    [repo loadAllWithSelectionId:@"  sel-1  " language:@"zh-CN" completion:^(NSArray<SUDOPGameListItem *> * _Nullable games, NSInteger errorCode, NSString * _Nullable errorMessage) {
        XCTAssertEqual(errorCode, 0);
        XCTAssertEqual(games.count, 3);
        XCTAssertEqualObjects(games[0].gameId, @"g1");
        XCTAssertEqualObjects(games[1].gameId, @"g2");
        XCTAssertEqualObjects(games[2].gameId, @"g3");
        XCTAssertEqualObjects(requestedPages, (@[@0, @1]));
        [exp fulfill];
    }];
    [self waitForExpectationsWithTimeout:2.0 handler:nil];
}

- (void)testFailsWhenPageNoDoesNotAdvance {
    FakeOPGameListGateway *gateway = [[FakeOPGameListGateway alloc] init];
    gateway.handler = ^(NSString *selectionId, SUDOPGameListOptions *options, OPGameListGatewayCompletion completion) {
        SUDOPGameListResult *res = [[SUDOPGameListResult alloc] init];
        res.pageNo = 0; // Stays 0 even on page 1
        res.total = 10;
        res.records = @[[self makeItem:@"g1"]];
        completion(res, nil);
    };

    OPRepository *repo = [[OPRepository alloc] initWithGateway:gateway];
    XCTestExpectation *exp = [self expectationWithDescription:@"page-mismatch"];
    [repo loadAllWithSelectionId:@"" language:@"en-US" completion:^(NSArray<SUDOPGameListItem *> * _Nullable games, NSInteger errorCode, NSString * _Nullable errorMessage) {
        XCTAssertNil(games);
        XCTAssertEqual(errorCode, -1);
        [exp fulfill];
    }];
    [self waitForExpectationsWithTimeout:2.0 handler:nil];
}

- (void)testCancelIgnoresStaleCallback {
    FakeOPGameListGateway *gateway = [[FakeOPGameListGateway alloc] init];
    __block OPGameListGatewayCompletion savedCompletion = nil;
    gateway.handler = ^(NSString *selectionId, SUDOPGameListOptions *options, OPGameListGatewayCompletion completion) {
        savedCompletion = completion;
    };

    OPRepository *repo = [[OPRepository alloc] initWithGateway:gateway];
    __block BOOL called = NO;
    [repo loadAllWithSelectionId:@"sel-1" language:@"en-US" completion:^(NSArray<SUDOPGameListItem *> * _Nullable games, NSInteger errorCode, NSString * _Nullable errorMessage) {
        called = YES;
    }];

    [repo cancel];
    SUDOPGameListResult *res = [[SUDOPGameListResult alloc] init];
    res.pageNo = 0;
    res.total = 1;
    res.records = @[[self makeItem:@"g1"]];
    savedCompletion(res, nil);

    XCTAssertFalse(called);
}

@end
