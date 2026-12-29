//
//  GIGameRoomMoreSheetView.h
//  QuickStart
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// Top-sliding "More" sheet with "Leave room" button, mirroring Android GIGameRoomMoreDialog.
@interface GIGameRoomMoreSheetView : UIView

@property (nonatomic, copy, nullable) void (^onTapExitRoom)(void);

- (void)showInView:(UIView *)superView;
- (void)dismiss;

@end

NS_ASSUME_NONNULL_END
