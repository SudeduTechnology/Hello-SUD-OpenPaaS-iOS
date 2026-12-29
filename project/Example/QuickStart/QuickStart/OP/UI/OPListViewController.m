//
//  OPListViewController.m
//  QuickStart
//

#import "OPListViewController.h"
#import <Masonry/Masonry.h>
#import <SDWebImage/SDWebImage.h>
#import <SUDGI/SUDOP.h>
#import "SUDDemoAppConfig.h"
#import "SUDDemoLanguageManager.h"
#import "OPRepository.h"
#import "OPPresentation.h"
#import "OPGameViewController.h"

static NSString * const kOPGameCellID = @"OPGameGridCell";

@interface OPGameGridCell : UICollectionViewCell
@property (nonatomic, strong) UIImageView *iconImageView;
@property (nonatomic, strong) UILabel *nameLabel;
@end

@implementation OPGameGridCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.iconImageView = [[UIImageView alloc] init];
        self.iconImageView.contentMode = UIViewContentModeScaleAspectFill;
        self.iconImageView.layer.cornerRadius = 12;
        self.iconImageView.clipsToBounds = YES;
        self.iconImageView.image = [UIImage imageNamed:@"icon_game_default"];
        [self.contentView addSubview:self.iconImageView];
        [self.iconImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.contentView).offset(8);
            make.centerX.equalTo(self.contentView);
            make.width.height.mas_equalTo(80);
        }];

        self.nameLabel = [[UILabel alloc] init];
        self.nameLabel.font = [UIFont systemFontOfSize:14];
        self.nameLabel.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
        self.nameLabel.textAlignment = NSTextAlignmentCenter;
        self.nameLabel.numberOfLines = 2;
        self.nameLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.iconImageView.mas_bottom).offset(8);
            make.leading.equalTo(self.contentView).offset(4);
            make.trailing.equalTo(self.contentView).offset(-4);
        }];
    }
    return self;
}

@end

@interface OPListViewController () <UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout>
@property (nonatomic, strong) UIButton *backButton;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, strong) UIView *stateContainer;
@property (nonatomic, strong) UIActivityIndicatorView *activityIndicator;
@property (nonatomic, strong) UILabel *statusLabel;
@property (nonatomic, strong) UIButton *retryButton;

@property (nonatomic, strong) OPRepository *repository;
@property (nonatomic, copy) NSArray<SUDOPGameListItem *> *games;
@property (nonatomic, copy) NSString *languageTag;
@property (nonatomic, assign) NSUInteger loadGeneration;
@property (nonatomic, assign) BOOL requestInFlight;
@end

@implementation OPListViewController

- (void)dealloc {
    self.loadGeneration++;
    [self.repository cancel];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.repository = [[OPRepository alloc] init];
    self.languageTag = [[SUDDemoLanguageManager sharedManager] currentSDKLanguageTag];
    self.games = @[];
    [self setupUI];
    [self startLoad];
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (void)setupUI {
    UIView *topBar = [[UIView alloc] init];
    [self.view addSubview:topBar];
    [topBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.leading.trailing.equalTo(self.view);
        make.height.mas_equalTo(48);
    }];

    self.backButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.backButton.titleLabel.font = [UIFont systemFontOfSize:15];
    [self.backButton setTitleColor:[UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0] forState:UIControlStateNormal];
    [self.backButton setTitle:SUDLocalizedString(@"common_back") forState:UIControlStateNormal];
    [self.backButton addTarget:self action:@selector(onTapBack) forControlEvents:UIControlEventTouchUpInside];
    [topBar addSubview:self.backButton];
    [self.backButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(topBar).offset(8);
        make.top.bottom.equalTo(topBar);
        make.width.mas_greaterThanOrEqualTo(48);
    }];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    self.titleLabel.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
    self.titleLabel.text = SUDLocalizedString(@"main_op");
    [topBar addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(topBar);
    }];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 8;
    layout.minimumInteritemSpacing = 8;
    layout.sectionInset = UIEdgeInsetsMake(12, 12, 24, 12);

    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor whiteColor];
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    self.collectionView.hidden = YES;
    [self.collectionView registerClass:[OPGameGridCell class] forCellWithReuseIdentifier:kOPGameCellID];
    [self.view addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topBar.mas_bottom);
        make.leading.trailing.bottom.equalTo(self.view);
    }];

    self.stateContainer = [[UIView alloc] init];
    [self.view addSubview:self.stateContainer];
    [self.stateContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.centerY.equalTo(self.collectionView);
        make.leading.greaterThanOrEqualTo(self.view).offset(24);
        make.trailing.lessThanOrEqualTo(self.view).offset(-24);
    }];

    UIStackView *stateStack = [[UIStackView alloc] init];
    stateStack.axis = UILayoutConstraintAxisVertical;
    stateStack.alignment = UIStackViewAlignmentCenter;
    stateStack.spacing = 14;
    [self.stateContainer addSubview:stateStack];
    [stateStack mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.stateContainer);
    }];

    self.activityIndicator = [[UIActivityIndicatorView alloc] initWithActivityIndicatorStyle:UIActivityIndicatorViewStyleLarge];
    self.activityIndicator.color = [UIColor colorWithRed:0x62/255.0 green:0x00/255.0 blue:0xEE/255.0 alpha:1.0];
    [stateStack addArrangedSubview:self.activityIndicator];

    self.statusLabel = [[UILabel alloc] init];
    self.statusLabel.font = [UIFont systemFontOfSize:15];
    self.statusLabel.textColor = [UIColor colorWithRed:0x66/255.0 green:0x66/255.0 blue:0x66/255.0 alpha:1.0];
    self.statusLabel.textAlignment = NSTextAlignmentCenter;
    self.statusLabel.numberOfLines = 0;
    [stateStack addArrangedSubview:self.statusLabel];

    self.retryButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.retryButton.backgroundColor = [UIColor colorWithRed:0x62/255.0 green:0x00/255.0 blue:0xEE/255.0 alpha:1.0];
    [self.retryButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.retryButton.titleLabel.font = [UIFont systemFontOfSize:15 weight:UIFontWeightMedium];
    self.retryButton.layer.cornerRadius = 6;
    self.retryButton.contentEdgeInsets = UIEdgeInsetsMake(10, 24, 10, 24);
    [self.retryButton setTitle:SUDLocalizedString(@"op_retry") forState:UIControlStateNormal];
    [self.retryButton addTarget:self action:@selector(startLoad) forControlEvents:UIControlEventTouchUpInside];
    self.retryButton.hidden = YES;
    [stateStack addArrangedSubview:self.retryButton];
}

- (void)onTapBack {
    self.loadGeneration++;
    self.requestInFlight = NO;
    [self.repository cancel];
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)startLoad {
    if (self.requestInFlight) {
        return;
    }
    NSUInteger generation = ++self.loadGeneration;
    self.requestInFlight = YES;
    [self showLoadingWithMessage:SUDLocalizedString(@"op_initializing_sdk")];

    SUDOPSDKConfiguration *config = [[SUDOPSDKConfiguration alloc] init];
    config.appId = [SUDDemoAppConfig opAppId];
    config.appKey = [SUDDemoAppConfig opAppKey];

    __weak typeof(self) weakSelf = self;
    [SUDOP initializeWithConfiguration:config completion:^(NSError * _Nullable error) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self || generation != self.loadGeneration) {
                return;
            }
            if (error) {
                [self showError:[NSString stringWithFormat:SUDLocalizedString(@"op_sdk_init_failed"), (long)error.code]];
                return;
            }
            [self loadGamesForGeneration:generation];
        });
    }];
}

- (void)loadGamesForGeneration:(NSUInteger)generation {
    [self showLoadingWithMessage:SUDLocalizedString(@"op_loading_games")];
    self.languageTag = [[SUDDemoLanguageManager sharedManager] currentSDKLanguageTag];

    __weak typeof(self) weakSelf = self;
    [self.repository loadAllWithSelectionId:[SUDDemoAppConfig opSelectionId]
                                   language:self.languageTag
                                 completion:^(NSArray<SUDOPGameListItem *> * _Nullable games, NSInteger errorCode, NSString * _Nullable errorMessage) {
        dispatch_async(dispatch_get_main_queue(), ^{
            __strong typeof(weakSelf) self = weakSelf;
            if (!self || generation != self.loadGeneration) {
                return;
            }
            if (errorCode != 0 || !games) {
                [self showError:[NSString stringWithFormat:SUDLocalizedString(@"op_game_list_failed"), (long)errorCode]];
                return;
            }
            self.requestInFlight = NO;
            self.games = games;
            [self.collectionView reloadData];
            if (games.count == 0) {
                [self showEmpty];
            } else {
                [self showContent];
            }
        });
    }];
}

- (void)showLoadingWithMessage:(NSString *)message {
    self.collectionView.hidden = YES;
    self.stateContainer.hidden = NO;
    self.activityIndicator.hidden = NO;
    [self.activityIndicator startAnimating];
    self.retryButton.hidden = YES;
    self.statusLabel.text = message;
}

- (void)showContent {
    self.collectionView.hidden = NO;
    self.stateContainer.hidden = YES;
    [self.activityIndicator stopAnimating];
}

- (void)showEmpty {
    self.collectionView.hidden = YES;
    self.stateContainer.hidden = NO;
    self.activityIndicator.hidden = YES;
    [self.activityIndicator stopAnimating];
    self.retryButton.hidden = NO;
    self.statusLabel.text = SUDLocalizedString(@"op_empty_games");
}

- (void)showError:(NSString *)message {
    self.requestInFlight = NO;
    self.collectionView.hidden = YES;
    self.stateContainer.hidden = NO;
    self.activityIndicator.hidden = YES;
    [self.activityIndicator stopAnimating];
    self.retryButton.hidden = NO;
    self.statusLabel.text = message;
}

#pragma mark - UICollectionView

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.games.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    OPGameGridCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:kOPGameCellID forIndexPath:indexPath];
    SUDOPGameListItem *item = self.games[indexPath.item];
    cell.nameLabel.text = [OPPresentation resolveNameForItem:item languageTag:self.languageTag];
    NSString *iconURLStr = [OPPresentation resolveIconForItem:item languageTag:self.languageTag];
    UIImage *placeholder = [UIImage imageNamed:@"icon_game_default"];
    if (iconURLStr.length > 0) {
        [cell.iconImageView sd_setImageWithURL:[NSURL URLWithString:iconURLStr] placeholderImage:placeholder];
    } else {
        cell.iconImageView.image = placeholder;
    }
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat availableWidth = CGRectGetWidth(collectionView.bounds) - 24.0 - 16.0;
    CGFloat width = floor(availableWidth / 3.0);
    return CGSizeMake(MAX(width, 88.0), 136.0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    if (self.requestInFlight || indexPath.item >= (NSInteger)self.games.count) {
        return;
    }
    SUDOPGameListItem *item = self.games[indexPath.item];
    NSString *name = [OPPresentation resolveNameForItem:item languageTag:self.languageTag];
    OPGameViewController *vc = [[OPGameViewController alloc] initWithGameId:item.gameId gameName:name];
    [self.navigationController pushViewController:vc animated:YES];
}

@end
