//
//  GIGameRoomMoreSheetView.m
//  QuickStart
//

#import "GIGameRoomMoreSheetView.h"
#import <Masonry/Masonry.h>
#import "SUDDemoLanguageManager.h"

@interface GIGameRoomMoreSheetView ()
@property (nonatomic, strong) UIView *dimView;
@property (nonatomic, strong) UIView *panelView;
@end

@implementation GIGameRoomMoreSheetView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.dimView = [[UIView alloc] init];
    self.dimView.backgroundColor = [UIColor clearColor];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismiss)];
    [self.dimView addGestureRecognizer:tap];
    [self addSubview:self.dimView];
    [self.dimView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];

    self.panelView = [[UIView alloc] init];
    self.panelView.backgroundColor = [UIColor blackColor];
    [self addSubview:self.panelView];

    UIControl *exitControl = [[UIControl alloc] init];
    [exitControl addTarget:self action:@selector(handleExit) forControlEvents:UIControlEventTouchUpInside];
    [self.panelView addSubview:exitControl];
    [exitControl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.panelView);
        make.top.equalTo(self.panelView.mas_safeAreaLayoutGuideTop).offset(33);
    }];

    UIImageView *iconView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_room_close"]];
    iconView.contentMode = UIViewContentModeScaleAspectFit;
    iconView.userInteractionEnabled = NO;
    [exitControl addSubview:iconView];
    [iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.centerX.equalTo(exitControl);
        make.width.height.mas_equalTo(56);
    }];

    UILabel *label = [[UILabel alloc] init];
    label.font = [UIFont systemFontOfSize:12];
    label.textColor = [UIColor whiteColor];
    label.textAlignment = NSTextAlignmentCenter;
    label.text = SUDLocalizedString(@"exit_room");
    label.userInteractionEnabled = NO;
    [exitControl addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(iconView.mas_bottom).offset(6);
        make.leading.trailing.bottom.equalTo(exitControl);
    }];
}

- (void)showInView:(UIView *)superView {
    if (!superView) return;
    [superView addSubview:self];
    [self mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(superView);
    }];

    CGFloat topInset = superView.safeAreaInsets.top;
    CGFloat panelHeight = 146.0 + topInset;
    [self.panelView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.leading.trailing.equalTo(self);
        make.height.mas_equalTo(panelHeight);
    }];
    [self layoutIfNeeded];

    self.panelView.transform = CGAffineTransformMakeTranslation(0, -panelHeight);
    [UIView animateWithDuration:0.22 animations:^{
        self.panelView.transform = CGAffineTransformIdentity;
    }];
}

- (void)dismiss {
    CGFloat panelHeight = CGRectGetHeight(self.panelView.bounds);
    [UIView animateWithDuration:0.18 animations:^{
        self.panelView.transform = CGAffineTransformMakeTranslation(0, -panelHeight);
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

- (void)handleExit {
    [self dismiss];
    if (self.onTapExitRoom) {
        self.onTapExitRoom();
    }
}

@end
