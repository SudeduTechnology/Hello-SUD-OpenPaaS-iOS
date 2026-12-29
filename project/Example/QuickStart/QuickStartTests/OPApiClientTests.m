//
//  OPApiClientTests.m
//  QuickStartTests
//

#import <XCTest/XCTest.h>
#import "OPApiClient.h"

@interface OPMockURLProtocol : NSURLProtocol
@property (class, nonatomic, copy, nullable) void (^requestHandler)(NSURLRequest *request, void (^respond)(NSInteger statusCode, NSData *data));
@end

@implementation OPMockURLProtocol

static void (^_mockHandler)(NSURLRequest *request, void (^respond)(NSInteger statusCode, NSData *data)) = nil;

+ (void (^)(NSURLRequest *, void (^)(NSInteger, NSData *)))requestHandler {
    return _mockHandler;
}

+ (void)setRequestHandler:(void (^)(NSURLRequest *, void (^)(NSInteger, NSData *)))requestHandler {
    _mockHandler = [requestHandler copy];
}

+ (BOOL)canInitWithRequest:(NSURLRequest *)request {
    return YES;
}

+ (NSURLRequest *)canonicalRequestForRequest:(NSURLRequest *)request {
    return request;
}

- (void)startLoading {
    if (_mockHandler) {
        __weak typeof(self) weakSelf = self;
        _mockHandler(self.request, ^(NSInteger statusCode, NSData *data) {
            __strong typeof(weakSelf) self = weakSelf;
            NSHTTPURLResponse *resp = [[NSHTTPURLResponse alloc] initWithURL:self.request.URL
                                                                  statusCode:statusCode
                                                                 HTTPVersion:@"HTTP/1.1"
                                                                headerFields:@{@"Content-Type": @"application/json"}];
            [self.client URLProtocol:self didReceiveResponse:resp cacheStoragePolicy:NSURLCacheStorageNotAllowed];
            if (data) {
                [self.client URLProtocol:self didLoadData:data];
            }
            [self.client URLProtocolDidFinishLoading:self];
        });
    }
}

- (void)stopLoading {
}

@end

@interface OPApiClientTests : XCTestCase
@property (nonatomic, copy) NSString *suiteName;
@property (nonatomic, strong) NSUserDefaults *defaults;
@property (nonatomic, strong) OPSessionStore *store;
@end

@implementation OPApiClientTests

- (void)setUp {
    [super setUp];
    self.suiteName = [NSString stringWithFormat:@"OPApiClientTests.%@", NSUUID.UUID.UUIDString];
    self.defaults = [[NSUserDefaults alloc] initWithSuiteName:self.suiteName];
    self.store = [[OPSessionStore alloc] initWithUserDefaults:self.defaults];
}

- (void)tearDown {
    OPMockURLProtocol.requestHandler = nil;
    [self.defaults removePersistentDomainForName:self.suiteName];
    [super tearDown];
}

- (void)testBuildLoginRequestBody {
    NSData *body = [OPApiClient buildLoginRequestBodyWithAppId:@"2134486389889302530"];
    NSDictionary *json = [NSJSONSerialization JSONObjectWithData:body options:0 error:nil];
    XCTAssertEqualObjects(json[@"appId"], @"2134486389889302530");
}

- (void)testParseLoginResponseSuccessAndFailure {
    NSString *validJson = @"{\"appToken\":\"tok-1\",\"appTokenExpiresIn\":3600,\"uid\":101,\"nickname\":\"Player\",\"avatarUrl\":\"https://a.com/1.png\",\"casdoorBound\":false}";
    NSError *err = nil;
    OPLoginResponse *resp = [OPApiClient parseLoginResponseData:[validJson dataUsingEncoding:NSUTF8StringEncoding] error:&err];
    XCTAssertNil(err);
    XCTAssertEqualObjects(resp.appToken, @"tok-1");
    XCTAssertEqual(resp.appTokenExpiresIn, 3600);
    XCTAssertEqual(resp.uid, 101);
    XCTAssertEqualObjects(resp.nickname, @"Player");

    NSString *invalidJson = @"{\"appToken\":\"\",\"appTokenExpiresIn\":0,\"uid\":0}";
    OPLoginResponse *bad = [OPApiClient parseLoginResponseData:[invalidJson dataUsingEncoding:NSUTF8StringEncoding] error:&err];
    XCTAssertNil(bad);
    XCTAssertNotNil(err);
}

- (void)testParseUserSignatureResponseSuccessAndFailure {
    NSString *validJson = @"{\"appId\":\"app-1\",\"user\":{\"id\":99,\"name\":\"N\",\"avatar\":\"A\"},\"userSignature\":\"sig-xyz\",\"expiresAt\":\"2027-01-01T00:00:00Z\"}";
    NSError *err = nil;
    OPUserSignatureResponse *resp = [OPApiClient parseUserSignatureResponseData:[validJson dataUsingEncoding:NSUTF8StringEncoding] error:&err];
    XCTAssertNil(err);
    XCTAssertEqualObjects(resp.appId, @"app-1");
    XCTAssertEqual(resp.uid, 99);
    XCTAssertEqualObjects(resp.nickname, @"N");
    XCTAssertEqualObjects(resp.userSignature, @"sig-xyz");

    NSString *missingUserJson = @"{\"appId\":\"app-1\",\"userSignature\":\"sig-xyz\"}";
    OPUserSignatureResponse *bad = [OPApiClient parseUserSignatureResponseData:[missingUserJson dataUsingEncoding:NSUTF8StringEncoding] error:&err];
    XCTAssertNil(bad);
    XCTAssertNotNil(err);
}

- (void)testRequestUserSignatureRecoversFrom401 {
    long long future = (long long)([[NSDate date] timeIntervalSince1970] * 1000.0) + 600000LL;
    OPSession *stale = [[OPSession alloc] initWithAppToken:@"stale-token"
                                          expiresAtEpochMs:future
                                                       uid:10
                                                  nickname:@"Old"
                                                 avatarUrl:@""
                                              casdoorBound:NO];
    XCTAssertTrue([self.store saveSession:stale]);

    __block NSInteger signatureCalls = 0;
    __block NSInteger loginCalls = 0;
    OPMockURLProtocol.requestHandler = ^(NSURLRequest *request, void (^respond)(NSInteger, NSData *)) {
        if ([request.URL.path isEqualToString:@"/api/openpaas/user-signature"]) {
            signatureCalls++;
            if (signatureCalls == 1) {
                XCTAssertEqualObjects([request valueForHTTPHeaderField:@"Authorization"], @"Bearer stale-token");
                respond(401, [NSData data]);
            } else {
                XCTAssertEqualObjects([request valueForHTTPHeaderField:@"Authorization"], @"Bearer fresh-token");
                NSString *json = @"{\"appId\":\"app-1\",\"user\":{\"id\":20,\"name\":\"New\",\"avatar\":\"\"},\"userSignature\":\"sig-fresh\",\"expiresAt\":\"\"}";
                respond(200, [json dataUsingEncoding:NSUTF8StringEncoding]);
            }
        } else if ([request.URL.path isEqualToString:@"/api/auth/login"]) {
            loginCalls++;
            XCTAssertGreaterThanOrEqual([request valueForHTTPHeaderField:@"Idempotency-Key"].length, 8);
            NSString *json = @"{\"appToken\":\"fresh-token\",\"appTokenExpiresIn\":3600,\"uid\":20,\"nickname\":\"New\",\"avatarUrl\":\"\",\"casdoorBound\":false}";
            respond(200, [json dataUsingEncoding:NSUTF8StringEncoding]);
        } else {
            respond(404, [NSData data]);
        }
    };

    NSURLSessionConfiguration *cfg = [NSURLSessionConfiguration ephemeralSessionConfiguration];
    cfg.protocolClasses = @[OPMockURLProtocol.class];
    NSURLSession *mockSession = [NSURLSession sessionWithConfiguration:cfg];

    OPApiClient *client = [[OPApiClient alloc] initWithSessionStore:self.store
                                                            baseURL:@"https://mock.sud.test"
                                                              appId:@"app-1"
                                                            session:mockSession];

    XCTestExpectation *exp = [self expectationWithDescription:@"user-signature-401-recovery"];
    [client requestUserSignatureWithCompletion:^(OPUserSignatureResponse * _Nullable response, NSInteger errorCode, NSString * _Nullable errorMessage) {
        XCTAssertEqual(errorCode, 0);
        XCTAssertEqualObjects(response.userSignature, @"sig-fresh");
        XCTAssertEqual(response.uid, 20);
        XCTAssertEqual(loginCalls, 1);
        XCTAssertEqual(signatureCalls, 2);
        [exp fulfill];
    }];
    [self waitForExpectationsWithTimeout:5.0 handler:nil];
}

@end
