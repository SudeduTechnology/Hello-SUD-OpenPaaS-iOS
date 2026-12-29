//
//  SUDDemoLanguageManager.h
//  QuickStart
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

FOUNDATION_EXPORT NSNotificationName const SUDDemoLanguageDidChangeNotification;
FOUNDATION_EXPORT NSErrorDomain const SUDDemoLanguageErrorDomain;

typedef NS_ENUM(NSInteger, SUDDemoLanguageErrorCode) {
    SUDDemoLanguageErrorEmpty = 1,
    SUDDemoLanguageErrorInvalid = 2,
};

#define SUDLocalizedString(key) [[SUDDemoLanguageManager sharedManager] localizedStringForKey:(key)]

/// Manages in-app language switching (Follow system + 7 built-in languages + custom BCP 47 tag),
/// keeps SUDOPWrappedClientKit synchronized, and computes language tags for OP and GI SDK calls.
@interface SUDDemoLanguageManager : NSObject

+ (instancetype)sharedManager;
- (instancetype)initWithUserDefaults:(NSUserDefaults *)userDefaults
                              bundle:(NSBundle *)bundle NS_DESIGNATED_INITIALIZER;
- (instancetype)init NS_UNAVAILABLE;

/// Built-in language tags: ["", "zh-CN", "en", "id", "pt", "th", "vi", "ru"].
+ (NSArray<NSString *> *)builtInLanguageTags;

/// Display labels for built-in choices (index 0 is localized "Follow system").
- (NSArray<NSString *> *)builtInDisplayLabels;

/// Selected index in builtInLanguageTags, or -1 if custom language is active.
- (NSInteger)selectedIndex;

/// Previously entered custom language tag (empty string if none).
- (NSString *)customLanguageTag;

/// Label shown on the home screen language button.
- (NSString *)selectedDisplayLabel;

/// Select a built-in language by index (0 = Follow system).
- (void)selectLanguageAtIndex:(NSInteger)index;

/// Validate and select a custom BCP 47 language tag (e.g. "vi-VN").
- (BOOL)selectCustomLanguage:(NSString *)languageTag error:(NSError * _Nullable * _Nullable)error;

/// Apply the persisted language to SUDOPWrappedClientKit on launch.
- (void)restoreApplicationLanguage;

/// Returns normalized language tag passed to OP/GI SDKs (e.g. "zh-CN", "en-US", "vi-VN").
- (NSString *)currentSDKLanguageTag;

/// Pure helper matching Android LanguageUtils.localeToLanguageTag.
+ (NSString *)normalizedSDKLanguageTagFromIdentifier:(nullable NSString *)identifier;

/// Validate BCP 47 tag format (e.g. "en", "zh-CN", "zh-Hans-CN", "vi-VN").
+ (BOOL)isValidLanguageTag:(nullable NSString *)tag;

/// Resolve localized string from Demo's .lproj bundles based on active language.
- (NSString *)localizedStringForKey:(NSString *)key;

@end

NS_ASSUME_NONNULL_END
