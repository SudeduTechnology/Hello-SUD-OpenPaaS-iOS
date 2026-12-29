//
//  GIGameRoomTopView.h
//  QuickStart
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface GIGameRoomTopView : UIView

@property (nonatomic, copy, nullable) void (^onTapSelectGame)(void);
@property (nonatomic, copy, nullable) void (^onTapMore)(void);

- (void)setRoomName:(NSString *)name;
- (void)setRoomIdText:(NSString *)roomIdText;
- (void)setSelectGameTitle:(NSString *)title;

@end

NS_ASSUME_NONNULL_END
