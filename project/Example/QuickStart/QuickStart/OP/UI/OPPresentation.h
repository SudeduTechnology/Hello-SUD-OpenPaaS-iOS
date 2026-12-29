//
//  OPPresentation.h
//  QuickStart
//

#import <Foundation/Foundation.h>
#import <SUDGI/SUDOPCommon.h>

NS_ASSUME_NONNULL_BEGIN

@interface OPPresentation : NSObject

+ (NSString *)resolveNameForItem:(nullable SUDOPGameListItem *)item languageTag:(nullable NSString *)languageTag;
+ (NSString *)resolveIconForItem:(nullable SUDOPGameListItem *)item languageTag:(nullable NSString *)languageTag;
+ (NSString *)resolveMapValue:(nullable NSDictionary<NSString *, NSString *> *)values languageTag:(nullable NSString *)languageTag;

@end

NS_ASSUME_NONNULL_END
