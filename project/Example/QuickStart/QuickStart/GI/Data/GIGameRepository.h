//
//  GIGameRepository.h
//  QuickStart
//

#import <Foundation/Foundation.h>
#import "GIGameModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface GIGameRepository : NSObject

+ (NSArray<GIGameModel *> *)gameList;

@end

NS_ASSUME_NONNULL_END
