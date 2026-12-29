//
//  GIQuickStartViewController.m
//  QuickStart
//

#import "GIQuickStartViewController.h"
#import <Masonry/Masonry.h>
#import "SUDDemoAppConfig.h"
#import "SUDDemoLanguageManager.h"
#import "GIGameRepository.h"
#import "GIGameRoomViewController.h"

static NSString * const kGIHomeGameCellID = @"GIHomeGameCell";
static NSString * const kGIHomeHeaderID = @"GIHomeBannerHeader";

@interface GIHomeGameCell : UICollectionViewCell
@property (nonatomic, strong) UIImageView *bgImageView;
@property (nonatomic, strong) UILabel *nameLabel;
@end

@implementation GIHomeGameCell

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentView.layer.cornerRadius = 8;
        self.contentView.clipsToBounds = YES;

        self.bgImageView = [[UIImageView alloc] init];
        self.bgImageView.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:self.bgImageView];
        [self.bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.contentView);
        }];

        self.nameLabel = [[UILabel alloc] init];
        self.nameLabel.font = [UIFont boldSystemFontOfSize:13];
        self.nameLabel.textColor = [UIColor whiteColor];
        self.nameLabel.shadowColor = [UIColor colorWithWhite:0.0 alpha:0.4];
        self.nameLabel.shadowOffset = CGSizeMake(0, 1);
        self.nameLabel.numberOfLines = 1;
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.leading.equalTo(self.contentView).offset(8);
            make.trailing.lessThanOrEqualTo(self.contentView).offset(-8);
            make.bottom.equalTo(self.contentView).offset(-8);
        }];
    }
    return self;
}

@end

@interface GIQuickStartViewController () <UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout, UITextFieldDelegate>
@property (nonatomic, strong) UITextField *roomTextField;
@property (nonatomic, strong) UIButton *enterButton;
@property (nonatomic, strong) UICollectionView *collectionView;
@property (nonatomic, copy) NSArray<GIGameModel *> *gameList;
@end

@implementation GIQuickStartViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    self.gameList = [GIGameRepository gameList];
    [self setupUI];
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return UIInterfaceOrientationMaskPortrait;
}

- (void)setupUI {
    UIView *topBar = [[UIView alloc] init];
    [self.view addSubview:topBar];
    [topBar mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop).offset(10);
        make.leading.trailing.equalTo(self.view);
    }];

    UIButton *backButton = [UIButton buttonWithType:UIButtonTypeSystem];
    backButton.titleLabel.font = [UIFont systemFontOfSize:15];
    [backButton setTitleColor:[UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0] forState:UIControlStateNormal];
    [backButton setTitle:SUDLocalizedString(@"common_back") forState:UIControlStateNormal];
    [backButton addTarget:self action:@selector(onTapBack) forControlEvents:UIControlEventTouchUpInside];
    [topBar addSubview:backButton];
    [backButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(topBar).offset(12);
        make.top.equalTo(topBar).offset(6);
        make.height.mas_equalTo(32);
    }];

    UIImageView *logoView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_default_avatar"]];
    logoView.contentMode = UIViewContentModeScaleAspectFill;
    logoView.clipsToBounds = YES;
    [topBar addSubview:logoView];
    [logoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(backButton.mas_trailing).offset(8);
        make.centerY.equalTo(backButton);
        make.width.mas_equalTo(52);
        make.height.mas_equalTo(24);
    }];

    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.font = [UIFont boldSystemFontOfSize:18];
    titleLabel.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
    titleLabel.text = SUDLocalizedString(@"main_top_title");
    [topBar addSubview:titleLabel];
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(logoView.mas_trailing).offset(6);
        make.centerY.equalTo(logoView);
    }];

    UILabel *siteLabel = [[UILabel alloc] init];
    siteLabel.font = [UIFont systemFontOfSize:12];
    siteLabel.textColor = [UIColor colorWithRed:0x66/255.0 green:0x66/255.0 blue:0x66/255.0 alpha:1.0];
    siteLabel.backgroundColor = [UIColor colorWithRed:0xDB/255.0 green:0xDE/255.0 blue:0xEC/255.0 alpha:0.4];
    siteLabel.layer.cornerRadius = 10;
    siteLabel.clipsToBounds = YES;
    siteLabel.textAlignment = NSTextAlignmentCenter;
    siteLabel.text = [NSString stringWithFormat:@"  %@  ", SUDLocalizedString(@"main_top_url")];
    [topBar addSubview:siteLabel];
    [siteLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(topBar).offset(-16);
        make.centerY.equalTo(logoView);
        make.height.mas_equalTo(20);
    }];

    UIView *inputContainer = [[UIView alloc] init];
    inputContainer.backgroundColor = [UIColor colorWithRed:0xF2/255.0 green:0xF3/255.0 blue:0xF7/255.0 alpha:1.0];
    inputContainer.layer.cornerRadius = 4;
    inputContainer.clipsToBounds = YES;
    [topBar addSubview:inputContainer];
    [inputContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(logoView.mas_bottom).offset(14);
        make.leading.equalTo(topBar).offset(16);
        make.trailing.equalTo(topBar).offset(-16);
        make.height.mas_equalTo(32);
        make.bottom.equalTo(topBar).offset(-12);
    }];

    self.enterButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.enterButton.backgroundColor = [UIColor blackColor];
    [self.enterButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.enterButton.titleLabel.font = [UIFont systemFontOfSize:12];
    [self.enterButton setTitle:SUDLocalizedString(@"enter") forState:UIControlStateNormal];
    self.enterButton.contentEdgeInsets = UIEdgeInsetsMake(0, 10, 0, 10);
    self.enterButton.hidden = YES;
    [self.enterButton addTarget:self action:@selector(onTapEnterRoom) forControlEvents:UIControlEventTouchUpInside];
    [inputContainer addSubview:self.enterButton];
    [self.enterButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.trailing.equalTo(inputContainer);
        make.width.mas_greaterThanOrEqualTo(44);
    }];

    self.roomTextField = [[UITextField alloc] init];
    self.roomTextField.font = [UIFont systemFontOfSize:14];
    self.roomTextField.textColor = [UIColor blackColor];
    self.roomTextField.placeholder = [SUDDemoAppConfig giDefaultRoomId];
    self.roomTextField.keyboardType = UIKeyboardTypeNumberPad;
    self.roomTextField.returnKeyType = UIReturnKeyGo;
    self.roomTextField.delegate = self;
    [self.roomTextField addTarget:self action:@selector(onRoomTextChanged:) forControlEvents:UIControlEventEditingChanged];
    [inputContainer addSubview:self.roomTextField];
    [self.roomTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(inputContainer).offset(10);
        make.trailing.equalTo(self.enterButton.mas_leading).offset(-6);
        make.top.bottom.equalTo(inputContainer);
    }];

    UICollectionViewFlowLayout *layout = [[UICollectionViewFlowLayout alloc] init];
    layout.minimumLineSpacing = 10;
    layout.minimumInteritemSpacing = 10;
    layout.sectionInset = UIEdgeInsetsMake(10, 16, 20, 16);

    self.collectionView = [[UICollectionView alloc] initWithFrame:CGRectZero collectionViewLayout:layout];
    self.collectionView.backgroundColor = [UIColor whiteColor];
    self.collectionView.delegate = self;
    self.collectionView.dataSource = self;
    self.collectionView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.collectionView registerClass:[GIHomeGameCell class] forCellWithReuseIdentifier:kGIHomeGameCellID];
    [self.collectionView registerClass:[UICollectionReusableView class]
            forSupplementaryViewOfKind:UICollectionElementKindSectionHeader
                   withReuseIdentifier:kGIHomeHeaderID];
    [self.view addSubview:self.collectionView];
    [self.collectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topBar.mas_bottom);
        make.leading.trailing.bottom.equalTo(self.view);
    }];

    UITapGestureRecognizer *dismissTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismissKeyboard)];
    dismissTap.cancelsTouchesInView = NO;
    [self.view addGestureRecognizer:dismissTap];
}

- (void)dismissKeyboard {
    [self.view endEditing:YES];
}

- (void)onTapBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)onRoomTextChanged:(UITextField *)textField {
    NSString *trimmed = [self currentInputRoomId];
    self.enterButton.hidden = (trimmed.length == 0);
}

- (NSString *)currentInputRoomId {
    return [self.roomTextField.text stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]] ?: @"";
}

- (void)onTapEnterRoom {
    [self dismissKeyboard];
    NSString *inputRoomId = [self currentInputRoomId];
    if (inputRoomId.length == 0) {
        return;
    }
    [self openGameRoomWithRoomId:inputRoomId gameId:0];
}

- (void)openGameRoomWithRoomId:(NSString *)roomId gameId:(int64_t)gameId {
    GIGameRoomViewController *vc = [[GIGameRoomViewController alloc] initWithRoomId:roomId gameId:gameId];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark - UITextFieldDelegate

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    NSString *updated = [textField.text stringByReplacingCharactersInRange:range withString:string];
    return updated.length <= 50;
}

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self onTapEnterRoom];
    return YES;
}

#pragma mark - UICollectionView

- (NSInteger)collectionView:(UICollectionView *)collectionView numberOfItemsInSection:(NSInteger)section {
    return self.gameList.count;
}

- (UICollectionViewCell *)collectionView:(UICollectionView *)collectionView cellForItemAtIndexPath:(NSIndexPath *)indexPath {
    GIHomeGameCell *cell = [collectionView dequeueReusableCellWithReuseIdentifier:kGIHomeGameCellID forIndexPath:indexPath];
    GIGameModel *model = self.gameList[indexPath.item];
    cell.bgImageView.image = [UIImage imageNamed:model.homeGamePic];
    cell.nameLabel.text = model.gameName;
    return cell;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout referenceSizeForHeaderInSection:(NSInteger)section {
    return CGSizeMake(CGRectGetWidth(collectionView.bounds), 96);
}

- (UICollectionReusableView *)collectionView:(UICollectionView *)collectionView viewForSupplementaryElementOfKind:(NSString *)kind atIndexPath:(NSIndexPath *)indexPath {
    UICollectionReusableView *header = [collectionView dequeueReusableSupplementaryViewOfKind:kind withReuseIdentifier:kGIHomeHeaderID forIndexPath:indexPath];
    for (UIView *sub in header.subviews) {
        [sub removeFromSuperview];
    }
    UIImageView *banner = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_quick_start"]];
    banner.contentMode = UIViewContentModeScaleAspectFill;
    banner.layer.cornerRadius = 8;
    banner.layer.maskedCorners = kCALayerMinXMinYCorner | kCALayerMaxXMinYCorner;
    banner.clipsToBounds = YES;
    [header addSubview:banner];
    [banner mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(header).offset(8);
        make.leading.equalTo(header).offset(16);
        make.trailing.equalTo(header).offset(-16);
        make.bottom.equalTo(header);
    }];
    return header;
}

- (CGSize)collectionView:(UICollectionView *)collectionView layout:(UICollectionViewLayout *)collectionViewLayout sizeForItemAtIndexPath:(NSIndexPath *)indexPath {
    CGFloat availableWidth = CGRectGetWidth(collectionView.bounds) - 32.0 - 20.0;
    CGFloat width = floor(availableWidth / 3.0);
    return CGSizeMake(MAX(width, 90.0), 64.0);
}

- (void)collectionView:(UICollectionView *)collectionView didSelectItemAtIndexPath:(NSIndexPath *)indexPath {
    [self dismissKeyboard];
    GIGameModel *model = self.gameList[indexPath.item];
    [self openGameRoomWithRoomId:[SUDDemoAppConfig giDefaultRoomId] gameId:model.gameId];
}

@end
