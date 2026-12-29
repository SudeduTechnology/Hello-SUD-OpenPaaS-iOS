//
//  GIGameRoomTopView.m
//  QuickStart
//

#import "GIGameRoomTopView.h"
#import <Masonry/Masonry.h>
#import "SUDDemoLanguageManager.h"

@interface GIGameRoomTopView ()
@property (nonatomic, strong) UILabel *nameLabel;
@property (nonatomic, strong) UILabel *roomIdLabel;
@property (nonatomic, strong) UILabel *selectGameLabel;
@end

@implementation GIGameRoomTopView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.backgroundColor = [UIColor clearColor];

    UIStackView *leftStack = [[UIStackView alloc] init];
    leftStack.axis = UILayoutConstraintAxisVertical;
    leftStack.spacing = 2;
    [self addSubview:leftStack];
    [leftStack mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self).offset(16);
        make.centerY.equalTo(self);
    }];

    self.nameLabel = [[UILabel alloc] init];
    self.nameLabel.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
    self.nameLabel.textColor = [UIColor whiteColor];
    [leftStack addArrangedSubview:self.nameLabel];

    self.roomIdLabel = [[UILabel alloc] init];
    self.roomIdLabel.font = [UIFont systemFontOfSize:10];
    self.roomIdLabel.textColor = [UIColor colorWithWhite:1.0 alpha:0.6];
    [leftStack addArrangedSubview:self.roomIdLabel];

    UIButton *moreButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [moreButton setImage:[UIImage imageNamed:@"ic_room_more"] forState:UIControlStateNormal];
    moreButton.imageView.contentMode = UIViewContentModeScaleAspectFit;
    [moreButton addTarget:self action:@selector(handleTapMore) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:moreButton];
    [moreButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(self).offset(-11);
        make.centerY.equalTo(self);
        make.width.mas_equalTo(29);
        make.height.mas_equalTo(34);
    }];

    UIControl *selectControl = [[UIControl alloc] init];
    selectControl.backgroundColor = [UIColor colorWithWhite:1.0 alpha:0.16];
    selectControl.layer.cornerRadius = 10;
    selectControl.layer.borderWidth = 0.5;
    selectControl.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.3].CGColor;
    [selectControl addTarget:self action:@selector(handleTapSelectGame) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:selectControl];
    [selectControl mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(moreButton.mas_leading).offset(-12);
        make.centerY.equalTo(self);
        make.height.mas_equalTo(22);
    }];

    self.selectGameLabel = [[UILabel alloc] init];
    self.selectGameLabel.font = [UIFont systemFontOfSize:12];
    self.selectGameLabel.textColor = [UIColor whiteColor];
    self.selectGameLabel.text = SUDLocalizedString(@"select_game");
    self.selectGameLabel.userInteractionEnabled = NO;
    [selectControl addSubview:self.selectGameLabel];

    UIImageView *arrowView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_select_game_arrow"]];
    arrowView.contentMode = UIViewContentModeScaleAspectFit;
    arrowView.userInteractionEnabled = NO;
    [selectControl addSubview:arrowView];

    [self.selectGameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(selectControl).offset(8);
        make.centerY.equalTo(selectControl);
        make.width.mas_lessThanOrEqualTo(96);
    }];
    [arrowView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self.selectGameLabel.mas_trailing).offset(4);
        make.trailing.equalTo(selectControl).offset(-8);
        make.centerY.equalTo(selectControl);
        make.width.height.mas_equalTo(10);
    }];

    [leftStack mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.lessThanOrEqualTo(selectControl.mas_leading).offset(-8);
    }];
}

- (void)setRoomName:(NSString *)name {
    self.nameLabel.text = name;
}

- (void)setRoomIdText:(NSString *)roomIdText {
    self.roomIdLabel.text = roomIdText;
}

- (void)setSelectGameTitle:(NSString *)title {
    self.selectGameLabel.text = title;
}

- (void)handleTapSelectGame {
    if (self.onTapSelectGame) {
        self.onTapSelectGame();
    }
}

- (void)handleTapMore {
    if (self.onTapMore) {
        self.onTapMore();
    }
}

@end
