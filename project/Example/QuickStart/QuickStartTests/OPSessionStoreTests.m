//
//  OPSessionStoreTests.m
//  QuickStartTests
//

#import <XCTest/XCTest.h>
#import "OPSessionStore.h"

@interface OPSessionStoreTests : XCTestCase
@property (nonatomic, copy) NSString *suiteName;
@property (nonatomic, strong) NSUserDefaults *defaults;
@property (nonatomic, strong) OPSessionStore *store;
@end

@implementation OPSessionStoreTests

- (void)setUp {
    [super setUp];
    self.suiteName = [NSString stringWithFormat:@"OPSessionStoreTests.%@", NSUUID.UUID.UUIDString];
    self.defaults = [[NSUserDefaults alloc] initWithSuiteName:self.suiteName];
    self.store = [[OPSessionStore alloc] initWithUserDefaults:self.defaults];
}

- (void)tearDown {
    [self.defaults removePersistentDomainForName:self.suiteName];
    [super tearDown];
}

- (void)testSaveReadAndClearSession {
    long long now = 1700000000000LL;
    OPSession *session = [[OPSession alloc] initWithAppToken:@"token-abc"
                                            expiresAtEpochMs:now + 60000LL
                                                         uid:42
                                                    nickname:@"Alice"
                                                   avatarUrl:@"https://example.com/a.png"
                                                casdoorBound:YES];
    XCTAssertTrue([self.store saveSession:session nowEpochMs:now]);

    OPSession *valid = [self.store getValidSessionAtEpochMs:now + 1000LL];
    XCTAssertNotNil(valid);
    XCTAssertEqualObjects(valid.appToken, @"token-abc");
    XCTAssertEqual(valid.uid, 42);
    XCTAssertEqualObjects(valid.nickname, @"Alice");
    XCTAssertEqualObjects(valid.avatarUrl, @"https://example.com/a.png");
    XCTAssertTrue(valid.casdoorBound);

    XCTAssertNil([self.store getValidSessionAtEpochMs:now + 60000LL]);

    [self.store clearSession];
    XCTAssertNil([self.store readSession]);
}

- (void)testRejectsExpiredOrInvalidSessionOnSave {
    long long now = 1700000000000LL;
    OPSession *expired = [[OPSession alloc] initWithAppToken:@"tok"
                                            expiresAtEpochMs:now - 1
                                                         uid:1
                                                    nickname:@"Bob"
                                                   avatarUrl:@""
                                                casdoorBound:NO];
    XCTAssertFalse([self.store saveSession:expired nowEpochMs:now]);

    OPSession *emptyToken = [[OPSession alloc] initWithAppToken:@"   "
                                               expiresAtEpochMs:now + 10000LL
                                                            uid:1
                                                       nickname:@"Bob"
                                                      avatarUrl:@""
                                                   casdoorBound:NO];
    XCTAssertFalse([self.store saveSession:emptyToken nowEpochMs:now]);
}

- (void)testIdempotencyKeyIsStableAcrossCalls {
    NSString *first = [self.store getOrCreateIdempotencyKey];
    NSString *second = [self.store getOrCreateIdempotencyKey];
    XCTAssertGreaterThanOrEqual(first.length, 8);
    XCTAssertEqualObjects(first, second);
}

@end
