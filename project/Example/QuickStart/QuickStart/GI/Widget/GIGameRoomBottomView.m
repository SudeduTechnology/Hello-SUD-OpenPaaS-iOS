//
//  GIGameRoomBottomView.m
//  QuickStart
//

#import "GIGameRoomBottomView.h"
#import <Masonry/Masonry.h>
#import "SUDDemoLanguageManager.h"

@interface GIGameRoomBottomView ()
@property (nonatomic, strong) UIButton *micButton;
@property (nonatomic, strong) UILabel *inputLabel;
@property (nonatomic, strong) UIImageView *giftImageView;
@end

@implementation GIGameRoomBottomView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor clearColor];

    self.micButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.micButton.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.4];
    self.micButton.layer.cornerRadius = 16;
    self.micButton.clipsToBounds = YES;
    self.micButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
    self.micButton.imageEdgeInsets = UIEdgeInsetsMake(6, 18, 6, 18);
    [self.micButton setImage:[UIImage imageNamed:@"ic_mic_closed"] forState:UIControlStateNormal];
    [self.micButton addTarget:self action:@selector(onTapMic) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.micButton];
    [self.micButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self).offset(16);
        make.centerY.equalTo(self);
        make.width.mas_equalTo(56);
        make.height.mas_equalTo(32);
    }];

    self.giftImageView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_gift"]];
    self.giftImageView.contentMode = UIViewContentModeScaleAspectFit;
    [self addSubview:self.giftImageView];
    [self.giftImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(self).offset(-16);
        make.centerY.equalTo(self);
        make.width.height.mas_equalTo(32);
    }];

    UIView *inputPill = [[UIView alloc] init];
    inputPill.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.4];
    inputPill.layer.cornerRadius = 16;
    [self addSubview:inputPill];
    [inputPill mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self.micButton.mas_trailing).offset(12);
        make.trailing.equalTo(self.giftImageView.mas_leading).offset(-12);
        make.centerY.equalTo(self);
        make.height.mas_equalTo(32);
    }];

    self.inputLabel = [[UILabel alloc] init];
    self.inputLabel.font = [UIFont systemFontOfSize:12];
    self.inputLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.5];
    self.inputLabel.text = SUDLocalizedString(@"audio_chat_hint");
    [inputPill addSubview:self.inputLabel];
    [self.inputLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(inputPill).offset(12);
        make.trailing.equalTo(inputPill).offset(-12);
        make.centerY.equalTo(inputPill);
    }];
}

- (void)onTapMic {
    self.micOpened = !self.micOpened;
}

- (void)setMicOpened:(BOOL)micOpened {
    _micOpened = micOpened;
    UIImage *img = [UIImage imageNamed:(micOpened ? @"ic_mic_opened" : @"ic_mic_closed")];
    [self.micButton setImage:img forState:UIControlStateNormal];
}

@end
