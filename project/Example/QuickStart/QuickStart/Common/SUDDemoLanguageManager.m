//
//  SUDDemoLanguageManager.m
//  QuickStart
//

#import "SUDDemoLanguageManager.h"
#import <SUDOPWrappedClientKit/SUDOPWCKLanguageHelper.h>

NSNotificationName const SUDDemoLanguageDidChangeNotification = @"SUDDemoLanguageDidChangeNotification";
NSErrorDomain const SUDDemoLanguageErrorDomain = @"com.sud.demo.language";

static NSString * const kKeySelectedTag = @"sud_gi_selected_language_tag";
static NSString * const kKeyCustomTag = @"sud_gi_custom_language";
static NSString * const kKeyCustomSelected = @"sud_gi_custom_language_selected";

@interface SUDDemoLanguageManager ()
@property (nonatomic, strong) NSUserDefaults *userDefaults;
@property (nonatomic, strong) NSBundle *resourceBundle;
@property (nonatomic, strong) NSMutableDictionary<NSString *, NSBundle *> *bundleCache;
@end

@implementation SUDDemoLanguageManager

+ (instancetype)sharedManager {
    static SUDDemoLanguageManager *manager = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        manager = [[SUDDemoLanguageManager alloc] initWithUserDefaults:[NSUserDefaults standardUserDefaults]
                                                                bundle:[NSBundle mainBundle]];
    });
    return manager;
}

- (instancetype)initWithUserDefaults:(NSUserDefaults *)userDefaults
                              bundle:(NSBundle *)bundle {
    self = [super init];
    if (self) {
        _userDefaults = userDefaults ?: [NSUserDefaults standardUserDefaults];
        _resourceBundle = bundle ?: [NSBundle mainBundle];
        _bundleCache = [NSMutableDictionary dictionary];
    }
    return self;
}

+ (NSArray<NSString *> *)builtInLanguageTags {
    return @[@"", @"zh-CN", @"en", @"id", @"pt", @"th", @"vi", @"ru"];
}

- (NSArray<NSString *> *)builtInDisplayLabels {
    NSArray<NSString *> *tags = [self.class builtInLanguageTags];
    NSMutableArray<NSString *> *labels = [NSMutableArray arrayWithCapacity:tags.count];
    [labels addObject:[self localizedStringForKey:@"sud_gi_language_system"]];
    for (NSUInteger i = 1; i < tags.count; i++) {
        NSString *tag = tags[i];
        NSLocale *locale = [NSLocale localeWithLocaleIdentifier:tag];
        NSString *langCode = [locale objectForKey:NSLocaleLanguageCode] ?: tag;
        NSString *display = [locale displayNameForKey:NSLocaleLanguageCode value:langCode];
        if (display.length == 0) {
            display = tag;
        }
        [labels addObject:display];
    }
    return [labels copy];
}

- (NSInteger)selectedIndex {
    if ([self.userDefaults boolForKey:kKeyCustomSelected]) {
        NSString *custom = [self customLanguageTag];
        if (custom.length > 0) {
            return -1;
        }
    }
    NSString *selectedTag = [self.userDefaults stringForKey:kKeySelectedTag];
    if (selectedTag.length == 0) {
        return 0;
    }
    NSArray<NSString *> *tags = [self.class builtInLanguageTags];
    for (NSUInteger i = 1; i < tags.count; i++) {
        if ([tags[i] caseInsensitiveCompare:selectedTag] == NSOrderedSame) {
            return (NSInteger)i;
        }
    }
    return 0;
}

- (NSString *)customLanguageTag {
    return [self.userDefaults stringForKey:kKeyCustomTag] ?: @"";
}

- (NSString *)selectedDisplayLabel {
    NSInteger index = [self selectedIndex];
    if (index < 0) {
        return [self customLanguageTag];
    }
    NSArray<NSString *> *labels = [self builtInDisplayLabels];
    if (index >= 0 && index < (NSInteger)labels.count) {
        return labels[index];
    }
    return [self localizedStringForKey:@"sud_gi_language_system"];
}

- (void)selectLanguageAtIndex:(NSInteger)index {
    NSArray<NSString *> *tags = [self.class builtInLanguageTags];
    if (index < 0 || index >= (NSInteger)tags.count) {
        return;
    }
    if (index == [self selectedIndex]) {
        return;
    }
    [self.userDefaults setBool:NO forKey:kKeyCustomSelected];
    [self.userDefaults setObject:tags[index] forKey:kKeySelectedTag];
    [self.userDefaults synchronize];
    [self applyCurrentLanguageAndNotify:YES];
}

- (BOOL)selectCustomLanguage:(NSString *)languageTag error:(NSError * _Nullable * _Nullable)error {
    NSString *trimmed = [languageTag stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
    if (trimmed.length == 0) {
        if (error) {
            *error = [NSError errorWithDomain:SUDDemoLanguageErrorDomain
                                         code:SUDDemoLanguageErrorEmpty
                                     userInfo:@{NSLocalizedDescriptionKey: [self localizedStringForKey:@"sud_gi_language_custom_empty"]}];
        }
        return NO;
    }
    if (![self.class isValidLanguageTag:trimmed]) {
        if (error) {
            *error = [NSError errorWithDomain:SUDDemoLanguageErrorDomain
                                         code:SUDDemoLanguageErrorInvalid
                                     userInfo:@{NSLocalizedDescriptionKey: [self localizedStringForKey:@"sud_gi_language_custom_invalid"]}];
        }
        return NO;
    }
    [self.userDefaults setObject:trimmed forKey:kKeyCustomTag];
    [self.userDefaults setBool:YES forKey:kKeyCustomSelected];
    [self.userDefaults synchronize];
    [self applyCurrentLanguageAndNotify:YES];
    return YES;
}

- (void)restoreApplicationLanguage {
    [self applyCurrentLanguageAndNotify:NO];
}

- (NSString *)activeRawLanguageTag {
    NSInteger index = [self selectedIndex];
    if (index < 0) {
        return [self customLanguageTag];
    }
    if (index == 0) {
        return NSLocale.preferredLanguages.firstObject ?: @"en";
    }
    return [self.class builtInLanguageTags][index];
}

- (NSString *)currentSDKLanguageTag {
    return [self.class normalizedSDKLanguageTagFromIdentifier:[self activeRawLanguageTag]];
}

+ (NSString *)normalizedSDKLanguageTagFromIdentifier:(nullable NSString *)identifier {
    NSString *raw = [identifier stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (raw.length == 0) {
        return @"en-US";
    }
    NSString *normalized = [raw stringByReplacingOccurrencesOfString:@"_" withString:@"-"];
    NSDictionary<NSString *, NSString *> *components = [NSLocale componentsFromLocaleIdentifier:normalized];
    NSString *language = [components[NSLocaleLanguageCode] lowercaseString];
    NSString *country = [components[NSLocaleCountryCode] uppercaseString];

    if (language.length == 0) {
        return normalized;
    }
    if ([language isEqualToString:@"in"]) {
        language = @"id";
    }

    if (country.length > 0) {
        return [NSString stringWithFormat:@"%@-%@", language, country];
    }

    // Default region mapping matching Android LanguageUtils.localeToLanguageTag
    static NSDictionary<NSString *, NSString *> *defaultCountryMap = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        defaultCountryMap = @{
            @"zh": @"CN",
            @"en": @"US",
            @"ar": @"SA",
            @"id": @"ID",
            @"ms": @"MY",
            @"th": @"TH",
            @"vi": @"VN",
            @"ko": @"KR",
            @"es": @"ES",
            @"ja": @"JP",
        };
    });

    NSString *script = components[NSLocaleScriptCode];
    if ([language isEqualToString:@"zh"] && script.length > 0 && [script caseInsensitiveCompare:@"Hant"] == NSOrderedSame) {
        return @"zh-TW";
    }
    NSString *defaultCountry = defaultCountryMap[language];
    if (defaultCountry.length > 0) {
        return [NSString stringWithFormat:@"%@-%@", language, defaultCountry];
    }
    return language;
}

+ (BOOL)isValidLanguageTag:(nullable NSString *)tag {
    if (![tag isKindOfClass:[NSString class]]) {
        return NO;
    }
    NSString *trimmed = [tag stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    if (trimmed.length == 0 || trimmed.length > 35) {
        return NO;
    }
    // BCP 47 basic syntax: language (2-3 alpha) optionally followed by script (4 alpha),
    // region (2 alpha or 3 digits), and/or variants (alphanum 4-8).
    NSString *pattern = @"^[A-Za-z]{2,3}(-[A-Za-z]{4})?(-([A-Za-z]{2}|[0-9]{3}))?(-[A-Za-z0-9]{4,8})*$";
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:pattern options:0 error:nil];
    NSRange range = NSMakeRange(0, trimmed.length);
    return [regex firstMatchInString:trimmed options:0 range:range] != nil;
}

- (NSString *)localizedStringForKey:(NSString *)key {
    if (key.length == 0) {
        return @"";
    }
    NSString *lproj = [self resolvedLprojNameForTag:[self activeRawLanguageTag]];
    NSBundle *langBundle = [self bundleForLprojName:lproj];
    NSString *missing = @"__SUD_DEMO_MISSING__";
    if (langBundle) {
        NSString *val = [langBundle localizedStringForKey:key value:missing table:@"Localizable"];
        if (val && ![val isEqualToString:missing]) {
            return val;
        }
    }
    if (![lproj isEqualToString:@"en"]) {
        NSBundle *enBundle = [self bundleForLprojName:@"en"];
        if (enBundle) {
            NSString *val = [enBundle localizedStringForKey:key value:missing table:@"Localizable"];
            if (val && ![val isEqualToString:missing]) {
                return val;
            }
        }
    }
    return key;
}

#pragma mark - Private

- (void)applyCurrentLanguageAndNotify:(BOOL)shouldNotify {
    NSString *wrapperTag = [self wrapperLanguageTagForActiveTag:[self activeRawLanguageTag]];
    [SUDOPWCKLanguageHelper setPreferredLanguage:wrapperTag];

    if (!shouldNotify) {
        return;
    }
    void (^notifyBlock)(void) = ^{
        [[NSNotificationCenter defaultCenter] postNotificationName:SUDDemoLanguageDidChangeNotification
                                                            object:self];
    };
    if ([NSThread isMainThread]) {
        notifyBlock();
    } else {
        dispatch_async(dispatch_get_main_queue(), notifyBlock);
    }
}

- (NSString *)wrapperLanguageTagForActiveTag:(NSString *)rawTag {
    NSString *lproj = [self resolvedLprojNameForTag:rawTag];
    return lproj ?: @"en";
}

- (NSString *)resolvedLprojNameForTag:(NSString *)rawTag {
    if (rawTag.length == 0) {
        return @"en";
    }
    NSString *normalized = [rawTag stringByReplacingOccurrencesOfString:@"_" withString:@"-"];
    NSString *lower = [normalized lowercaseString];
    if ([lower hasPrefix:@"zh"]) {
        return @"zh-Hans";
    }
    if ([lower hasPrefix:@"in"] || [lower hasPrefix:@"id"]) {
        return @"id";
    }
    if ([lower hasPrefix:@"pt"]) {
        return @"pt";
    }
    if ([lower hasPrefix:@"th"]) {
        return @"th";
    }
    if ([lower hasPrefix:@"vi"]) {
        return @"vi";
    }
    if ([lower hasPrefix:@"ru"]) {
        return @"ru";
    }
    if ([lower hasPrefix:@"en"]) {
        return @"en";
    }
    return @"en";
}

- (nullable NSBundle *)bundleForLprojName:(NSString *)lprojName {
    if (lprojName.length == 0) {
        return nil;
    }
    @synchronized (self.bundleCache) {
        NSBundle *cached = self.bundleCache[lprojName];
        if (cached) {
            return cached;
        }
    }
    NSString *path = [self.resourceBundle pathForResource:lprojName ofType:@"lproj"];
    if (path.length == 0) {
        path = [self.resourceBundle pathForResource:lprojName ofType:@"lproj" inDirectory:@"Localization"];
    }
    if (path.length == 0) {
        return nil;
    }
    NSBundle *langBundle = [NSBundle bundleWithPath:path];
    if (langBundle) {
        @synchronized (self.bundleCache) {
            self.bundleCache[lprojName] = langBundle;
        }
    }
    return langBundle;
}

@end
