//
//  GIGameModeSheetView.m
//  QuickStart
//

#import "GIGameModeSheetView.h"
#import <Masonry/Masonry.h>
#import "GIGameRepository.h"
#import "SUDDemoLanguageManager.h"

static NSString * const kGIModeCellID = @"GIGameModeCell";
static NSString * const kGIModeHeaderID = @"GIGameModeHeader";

@interface GIGameModeCell : UICollectionViewCell
@property (nonatomic, strong) UIImageView *iconImageView;
@property (nonatomic, strong) UILabel *gamingBadgeLabel;
@property (nonatomic, strong) UILabel *nameLabel;
@end

@implementation GIGameModeCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.iconImageView = [[UIImageView alloc] init];
        self.iconImageView.contentMode = UIViewContentModeScaleAspectFill;
        self.iconImageView.layer.cornerRadius = 28;
        self.iconImageView.clipsToBounds = YES;
        [self.contentView addSubview:self.iconImageView];
        [self.iconImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(6);
            make.centerX.equalTo(self.contentView);
            make.width.height.mas_equalTo(56);
        }];

        self.gamingBadgeLabel = [[UILabel alloc] init];
        self.gamingBadgeLabel.font = [UIFont systemFontOfSize:9 weight:UIFontWeightMedium];
        self.gamingBadgeLabel.textColor = [UIColor whiteColor];
        self.gamingBadgeLabel.backgroundColor = [UIColor colorWithRed:0xFF/255.0 green:0x29/255.0 blue:0x59/255.0 alpha:1.0];
        self.gamingBadgeLabel.textAlignment = NSTextAlignmentCenter;
        self.gamingBadgeLabel.layer.cornerRadius = 7;
        self.gamingBadgeLabel.clipsToBounds = YES;
        self.gamingBadgeLabel.hidden = YES;
        [self.contentView addSubview:self.gamingBadgeLabel];
        [self.gamingBadgeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.iconImageView.mas_bottom).offset(2);
            make.centerX.equalTo(self.iconImageView);
            make.height.mas_equalTo(14);
            make.width.mas_greaterThanOrEqualTo(38);
        }];

        self.nameLabel = [[UILabel alloc] init];
        self.nameLabel.font = [UIFont systemFontOfSize:12];
        self.nameLabel.textColor = [UIColor colorWithRed:0x1A/255.0 green:0x1A/255.0 blue:0x1A/255.0 alpha:1.0];
        self.nameLabel.textAlignment = NSTextAlignmentCenter;
        self.nameLabel.numberOfLines = 2;
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.iconImageView.mas_bottom).offset(6);
            make.leading.equalTo(self.contentView).offset(2);
            make.trailing.equalTo(self.contentView).offset(-2);
        }];
    }
    return self;
}

@end

@interface GIGameModeSheetView () <UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (nonatomic, strong) UIView *dimView;
@property (nonatomic, strong) UIView *sheetView;
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, copy) NSArray<GIGameModel *> *items;
@end

@implementation GIGameModeSheetView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        NSMutableArray<GIGameModel *> *list = [NSMutableArray array];
        [list addObject:[GIGameModel modelWithGameId:0 gameName:SUDLocalizedString(@"close_game") homeGamePic:@"" gamePic:@"ic_close_game"]];
        [list addObjectsFromArray:[GIGameRepository gameList]];
        _items = [list copy];
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    self.dimView = [[UIView alloc] init];
    self.dimView.backgroundColor = [UIColor colorWithWhite:0.0 alpha:0.45];
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismiss)];
    [self.dimView addGestureRecognizer:tap];
    [self addSubview:self.dimView];
    [self.dimView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];

    self.sheetView = [[UIView alloc] init];
    self.sheetView.backgroundColor = [UIColor whiteColor];
    self.sheetView.layer.cornerRadius = 16;
    self.sheetView.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    self.sheetView.clipsToBounds = YES;
    [self addSubview:self.sheetView];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 12;
    layout.minimumInteritemSpacing = 6;
    layout.sectionInset = UIEdgeInsetsMake(6, 11, 24, 11);

    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor whiteColor];
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    [self.collectionView registerClass:[GIGameModeCell class] forCellWithReuseIdentifier:kGIModeCellID];
    [self.collectionView registerClass:[UICollectionReusableView class]
            forSupplementaryViewOfKind:UICollectionElementKindSectionHeader
                   withReuseIdentifier:kGIModeHeaderID];
    [self.sheetView addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.sheetView).offset(6);
        make.leading.trailing.bottom.equalTo(self.sheetView);
    }];
}

- (void)showInView:(UIView *)superView {
    if (!superView) return;
    [superView addSubview:self];
    [self mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(superView);
    }];

    CGFloat sheetHeight = floor(CGRectGetHeight(superView.bounds) * 0.7);
    [self.sheetView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.leading.trailing.bottom.equalTo(self);
        make.height.mas_equalTo(sheetHeight);
    }];
    [self layoutIfNeeded];

    self.dimView.alpha = 0;
    self.sheetView.transform = CGAffineTransformMakeTranslation(0, sheetHeight);
    [self.collectionView reloadData];

    [UIView animateWithDuration:0.25 animations:^{
        self.dimView.alpha = 1.0;
        self.sheetView.transform = CGAffineTransformIdentity;
    }];
}

- (void)dismiss {
    CGFloat sheetHeight = CGRectGetHeight(self.sheetView.bounds);
    [UIView animateWithDuration:0.2 animations:^{
        self.dimView.alpha = 0;
        self.sheetView.transform = CGAffineTransformMakeTranslation(0, sheetHeight);
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
    }];
}

#pragma mark - UICollectionView

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.items.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GIGameModeCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:kGIModeCellID forIndexPath:indexPath];
    GIGameModel *model = self.items[indexPath.item];
    cell.iconImageView.image = [UIImage imageNamed:model.gamePic];
    cell.nameLabel.text = model.gameName;
    if (model.gameId > 0 && model.gameId == self.playingGameId) {
        cell.gamingBadgeLabel.hidden = NO;
        cell.gamingBadgeLabel.text = [NSString stringWithFormat:@" %@ ", SUDLocalizedString(@"audio_gameing")];
    } else {
        cell.gamingBadgeLabel.hidden = YES;
    }
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section {
    return CGSizeMake(CGRectGetWidth(collectionView.bounds), 44);
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    UICollectionReusableView *header = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:kGIModeHeaderID forIndexPath:indexPath];
    for (UIView *sub in header.subviews) {
        [sub removeFromSuperview];
    }
    UILabel *label = [[UILabel alloc] init];
    label.font = [UIFont boldSystemFontOfSize:16];
    label.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
    label.text = SUDLocalizedString(@"select_game");
    [header addSubview:label];
    [label mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(header).offset(16);
        make.centerY.equalTo(header);
    }];
    return header;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat availableWidth = CGRectGetWidth(collectionView.bounds) - 22.0 - 18.0;
    CGFloat width = floor(availableWidth / 4.0);
    return CGSizeMake(MAX(width, 64.0), 96.0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    GIGameModel *model = self.items[indexPath.item];
    int64_t selectedId = model.gameId;
    [self dismiss];
    if (self.onSelectGame) {
        self.onSelectGame(selectedId);
    }
}

@end
