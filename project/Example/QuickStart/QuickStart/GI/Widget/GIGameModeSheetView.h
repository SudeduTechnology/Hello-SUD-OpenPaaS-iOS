//
//  GIGameModeSheetView.h
//  QuickStart
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// Bottom sheet for choosing or closing a GI game, mirroring Android GIGameModeDialog.
@interface GIGameModeSheetView : UIView

@property (nonatomic, assign) int64_t playingGameId;
@property (nonatomic, copy, nullable) void (^onSelectGame)(int64_t gameId);

- (void)showInView:(UIView *)superView;
- (void)dismiss;

@end

NS_ASSUME_NONNULL_END
