//
//  OPRepository.m
//  QuickStart
//

#import "OPRepository.h"
#import <SUDGI/SUDOP.h>

static const NSInteger kOPPageSize = 20;
static const NSInteger kOPMaxPageCount = 1000;

@interface SUDOPGameListGateway : NSObject <OPGameListGateway>
@end

@implementation SUDOPGameListGateway

- (void)loadWithSelectionId:(NSString *)selectionId
                    options:(SUDOPGameListOptions *)options
                 completion:(OPGameListGatewayCompletion)completion {
    if (selectionId.length == 0) {
        [SUDOP getGameListWithOptions:options completion:completion];
    } else {
        [SUDOP getGameListWithSelectionId:selectionId options:options completion:completion];
    }
}

@end

@interface OPRepository ()
@property (nonatomic, strong) id<OPGameListGateway> gateway;
@property (nonatomic, assign) NSUInteger generation;
@end

@implementation OPRepository

- (instancetype)init {
    return [self initWithGateway:[[SUDOPGameListGateway alloc] init]];
}

- (instancetype)initWithGateway:(id<OPGameListGateway>)gateway {
    self = [super init];
    if (self) {
        _gateway = gateway ?: [[SUDOPGameListGateway alloc] init];
        _generation = 0;
    }
    return self;
}

+ (NSString *)normalizeSelectionId:(nullable NSString *)selectionId {
    return [selectionId stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
}

- (void)loadAllWithSelectionId:(nullable NSString *)selectionId
                      language:(nullable NSString *)language
                    completion:(OPRepositoryCompletion)completion {
    NSUInteger requestGeneration = ++self.generation;
    NSMutableArray<SUDOPGameListItem *> *orderedGames = [NSMutableArray array];
    NSMutableSet<NSString *> *seenIds = [NSMutableSet set];
    [self loadPageWithSelectionId:[self.class normalizeSelectionId:selectionId]
                         language:language
                           pageNo:0
                     fetchedCount:0
                     orderedGames:orderedGames
                          seenIds:seenIds
                       generation:requestGeneration
                       completion:completion];
}

- (void)cancel {
    self.generation++;
}

- (void)loadPageWithSelectionId:(NSString *)selectionId
                       language:(nullable NSString *)language
                         pageNo:(NSInteger)pageNo
                   fetchedCount:(NSInteger)fetchedCount
                   orderedGames:(NSMutableArray<SUDOPGameListItem *> *)orderedGames
                        seenIds:(NSMutableSet<NSString *> *)seenIds
                     generation:(NSUInteger)requestGeneration
                     completion:(OPRepositoryCompletion)completion {
    if (requestGeneration != self.generation) {
        return;
    }
    if (pageNo >= kOPMaxPageCount) {
        if (completion) {
            completion(nil, -1, @"Game list exceeded the maximum page count");
        }
        return;
    }

    SUDOPGameListOptions *options = [[SUDOPGameListOptions alloc] init];
    options.pageNo = pageNo;
    options.pageSize = kOPPageSize;
    options.language = language;

    __weak typeof(self) weakSelf = self;
    [self.gateway loadWithSelectionId:selectionId options:options completion:^(SUDOPGameListResult * _Nullable result, NSError * _Nullable error) {
        __strong typeof(weakSelf) self = weakSelf;
        if (!self || requestGeneration != self.generation) {
            return;
        }
        if (error) {
            if (completion) {
                completion(nil, error.code, error.localizedDescription);
            }
            return;
        }
        if (!result) {
            if (completion) {
                completion(nil, -1, @"Game list response is empty");
            }
            return;
        }
        if (result.pageNo != pageNo) {
            if (completion) {
                completion(nil, -1, @"Game list page did not advance");
            }
            return;
        }

        NSArray<SUDOPGameListItem *> *records = result.records ?: @[];
        for (SUDOPGameListItem *item in records) {
            if (item && item.gameId.length > 0 && ![seenIds containsObject:item.gameId]) {
                [seenIds addObject:item.gameId];
                [orderedGames addObject:item];
            }
        }

        NSInteger nextFetched = fetchedCount + (NSInteger)records.count;
        if (records.count == 0 || nextFetched >= result.total) {
            if (completion) {
                completion([orderedGames copy], 0, nil);
            }
            return;
        }

        [self loadPageWithSelectionId:selectionId
                             language:language
                               pageNo:pageNo + 1
                         fetchedCount:nextFetched
                         orderedGames:orderedGames
                              seenIds:seenIds
                           generation:requestGeneration
                           completion:completion];
    }];
}

@end
