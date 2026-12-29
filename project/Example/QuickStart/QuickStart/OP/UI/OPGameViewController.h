//
//  OPGameViewController.h
//  QuickStart
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// OpenPaaS full-screen game screen mirroring Android OPActivity,
/// while preserving the iOS capsule "More" game info sheet and re-enter action.
@interface OPGameViewController : UIViewController

- (instancetype)initWithGameId:(NSString *)gameId gameName:(nullable NSString *)gameName NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
