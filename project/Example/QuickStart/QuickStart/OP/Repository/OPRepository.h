//
//  OPRepository.h
//  QuickStart
//

#import <Foundation/Foundation.h>
#import <SUDGI/SUDOPCommon.h>

NS_ASSUME_NONNULL_BEGIN

typedef void(^OPGameListGatewayCompletion)(SUDOPGameListResult * _Nullable result, NSError * _Nullable error);
typedef void(^OPRepositoryCompletion)(NSArray<SUDOPGameListItem *> * _Nullable games, NSInteger errorCode, NSString * _Nullable errorMessage);

@protocol OPGameListGateway <NSObject>
- (void)loadWithSelectionId:(NSString *)selectionId
                    options:(SUDOPGameListOptions *)options
                 completion:(OPGameListGatewayCompletion)completion;
@end

@interface OPRepository : NSObject

- (instancetype)init;
- (instancetype)initWithGateway:(id<OPGameListGateway>)gateway NS_DESIGNATED_INITIALIZER;

- (void)loadAllWithSelectionId:(nullable NSString *)selectionId
                      language:(nullable NSString *)language
                    completion:(OPRepositoryCompletion)completion;
- (void)cancel;

+ (NSString *)normalizeSelectionId:(nullable NSString *)selectionId;

@end

NS_ASSUME_NONNULL_END
