//
//  OPPresentation.m
//  QuickStart
//

#import "OPPresentation.h"

@implementation OPPresentation

+ (NSString *)resolveNameForItem:(nullable SUDOPGameListItem *)item languageTag:(nullable NSString *)languageTag {
    if (!item) {
        return @"";
    }
    NSString *name = [self resolveMapValue:item.gameName languageTag:languageTag];
    return name.length > 0 ? name : (item.gameId ?: @"");
}

+ (NSString *)resolveIconForItem:(nullable SUDOPGameListItem *)item languageTag:(nullable NSString *)languageTag {
    if (!item) {
        return @"";
    }
    NSString *icon = [self resolveMapValue:item.icon languageTag:languageTag];
    return icon.length > 0 ? icon : (item.gameIcon ?: @"");
}

+ (NSString *)resolveMapValue:(nullable NSDictionary<NSString *, NSString *> *)values languageTag:(nullable NSString *)languageTag {
    if (![values isKindOfClass:[NSDictionary class]] || values.count == 0) {
        return @"";
    }
    if (languageTag.length > 0) {
        NSString *exact = values[languageTag];
        if ([exact isKindOfClass:[NSString class]] && exact.length > 0) {
            return exact;
        }
        // BCP 47 parent fallback (e.g. zh-Hans-CN -> zh-Hans -> zh)
        NSString *candidate = [languageTag stringByReplacingOccurrencesOfString:@"_" withString:@"-"];
        while (candidate.length > 0) {
            for (NSString *key in values) {
                if ([key caseInsensitiveCompare:candidate] == NSOrderedSame) {
                    NSString *val = values[key];
                    if ([val isKindOfClass:[NSString class]] && val.length > 0) {
                        return val;
                    }
                }
            }
            NSRange range = [candidate rangeOfString:@"-" options:NSBackwardsSearch];
            if (range.location == NSNotFound) {
                break;
            }
            candidate = [candidate substringToIndex:range.location];
        }
    }
    NSString *defaultVal = values[@"default"];
    if ([defaultVal isKindOfClass:[NSString class]] && defaultVal.length > 0) {
        return defaultVal;
    }
    for (id value in values.allValues) {
        if ([value isKindOfClass:[NSString class]] && ((NSString *)value).length > 0) {
            return value;
        }
    }
    return @"";
}

@end
