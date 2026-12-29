//
//  GIGameRoomViewController.h
//  QuickStart
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// GI interactive game room screen mirroring Android GIGameActivity.
@interface GIGameRoomViewController : UIViewController

- (instancetype)initWithRoomId:(NSString *)roomId gameId:(int64_t)gameId NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithNibName:(nullable NSString *)nibNameOrNil bundle:(nullable NSBundle *)nibBundleOrNil NS_UNAVAILABLE;
- (nullable instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
