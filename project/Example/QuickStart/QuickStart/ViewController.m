//
//  ViewController.m
//  QuickStart
//

#import "ViewController.h"
#import <Masonry/Masonry.h>
#import <SUDGI/SUDGI.h>
#import "SUDDemoLanguageManager.h"
#import "SUDLanguageSettingsViewController.h"
#import "OPListViewController.h"
#import "GIQuickStartViewController.h"

@interface ViewController ()
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *buildInfoLabel;
@property (nonatomic, strong) UILabel *siteLabel;
@property (nonatomic, strong) UIButton *languageButton;
@property (nonatomic, strong) UIButton *opButton;
@property (nonatomic, strong) UIButton *giButton;
@end

@implementation ViewController

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    [self setupUI];
    [self refreshLocalizedUI];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(refreshLocalizedUI)
                                                 name:SUDDemoLanguageDidChangeNotification
                                               object:nil];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self refreshLocalizedUI];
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

    UIImageView *logoView = [[UIImageView alloc] initWithImage:[UIImage imageNamed:@"ic_default_avatar"]];
    logoView.contentMode = UIViewContentModeScaleAspectFill;
    logoView.clipsToBounds = YES;
    [topBar addSubview:logoView];
    [logoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(topBar).offset(16);
        make.top.equalTo(topBar).offset(10);
        make.width.mas_equalTo(52);
        make.height.mas_equalTo(24);
        make.bottom.equalTo(topBar).offset(-12);
    }];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    self.titleLabel.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
    [self.titleLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.titleLabel setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [topBar addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(logoView.mas_trailing).offset(6);
        make.centerY.equalTo(logoView);
    }];

    self.siteLabel = [[UILabel alloc] init];
    self.siteLabel.font = [UIFont systemFontOfSize:12];
    self.siteLabel.textColor = [UIColor colorWithRed:0x66/255.0 green:0x66/255.0 blue:0x66/255.0 alpha:1.0];
    self.siteLabel.textAlignment = NSTextAlignmentCenter;
    self.siteLabel.backgroundColor = [UIColor colorWithRed:0xDB/255.0 green:0xDE/255.0 blue:0xEC/255.0 alpha:0.4];
    self.siteLabel.layer.cornerRadius = 10;
    self.siteLabel.clipsToBounds = YES;
    [self.siteLabel setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.siteLabel setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [topBar addSubview:self.siteLabel];
    [self.siteLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.trailing.equalTo(topBar).offset(-16);
        make.centerY.equalTo(logoView);
        make.height.mas_equalTo(20);
        make.width.mas_greaterThanOrEqualTo(92);
    }];

    self.buildInfoLabel = [[UILabel alloc] init];
    self.buildInfoLabel.font = [UIFont boldSystemFontOfSize:10];
    self.buildInfoLabel.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
    self.buildInfoLabel.numberOfLines = 2;
    NSString *appVersion = [[NSBundle mainBundle] objectForInfoDictionaryKey:@"CFBundleShortVersionString"] ?: @"1.0";
#ifdef DEBUG
    NSString *buildType = @"debug";
#else
    NSString *buildType = @"release";
#endif
    self.buildInfoLabel.text = [NSString stringWithFormat:@"App: %@ %@\nSDK: %@", appVersion, buildType, [SUDGI getVersion]];
    [topBar addSubview:self.buildInfoLabel];
    [self.buildInfoLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self.titleLabel.mas_trailing).offset(8);
        make.trailing.equalTo(self.siteLabel.mas_leading).offset(-8);
        make.centerY.equalTo(logoView);
    }];

    UIScrollView *scrollView = [[UIScrollView alloc] init];
    scrollView.alwaysBounceVertical = YES;
    [self.view addSubview:scrollView];
    [scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topBar.mas_bottom);
        make.leading.trailing.bottom.equalTo(self.view);
    }];

    UIStackView *stackView = [[UIStackView alloc] init];
    stackView.axis = UILayoutConstraintAxisVertical;
    stackView.spacing = 16;
    stackView.alignment = UIStackViewAlignmentFill;
    [scrollView addSubview:stackView];
    [stackView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(scrollView).offset(16);
        make.leading.equalTo(scrollView).offset(27);
        make.trailing.equalTo(scrollView).offset(-27);
        make.width.equalTo(scrollView).offset(-54);
        make.bottom.equalTo(scrollView).offset(-16);
    }];

    self.languageButton = [self buildActionButtonWithAction:@selector(onTapLanguage)];
    self.opButton = [self buildActionButtonWithAction:@selector(onTapOpenPaaS)];
    self.giButton = [self buildActionButtonWithAction:@selector(onTapGI)];

    [stackView addArrangedSubview:self.languageButton];
    [stackView addArrangedSubview:self.opButton];
    [stackView addArrangedSubview:self.giButton];
}

- (UIButton *)buildActionButtonWithAction:(SEL)action {
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    btn.backgroundColor = [UIColor colorWithRed:0x62/255.0 green:0x00/255.0 blue:0xEE/255.0 alpha:1.0];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    btn.titleLabel.font = [UIFont systemFontOfSize:17 weight:UIFontWeightMedium];
    btn.titleLabel.numberOfLines = 1;
    btn.titleLabel.adjustsFontSizeToFitWidth = YES;
    btn.titleLabel.minimumScaleFactor = 0.8;
    btn.layer.cornerRadius = 6;
    btn.clipsToBounds = YES;
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(48);
    }];
    [btn addTarget:self action:action forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

- (void)refreshLocalizedUI {
    self.titleLabel.text = SUDLocalizedString(@"main_top_title");
    self.siteLabel.text = [NSString stringWithFormat:@"  %@  ", SUDLocalizedString(@"main_top_url")];

    NSString *langLabel = [[SUDDemoLanguageManager sharedManager] selectedDisplayLabel];
    NSString *langEntryTitle = [NSString stringWithFormat:SUDLocalizedString(@"sud_gi_language_entry"), langLabel];
    [self.languageButton setTitle:langEntryTitle forState:UIControlStateNormal];
    [self.opButton setTitle:SUDLocalizedString(@"main_op") forState:UIControlStateNormal];
    [self.giButton setTitle:SUDLocalizedString(@"main_gi_game") forState:UIControlStateNormal];
}

- (void)onTapLanguage {
    SUDLanguageSettingsViewController *vc = [[SUDLanguageSettingsViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)onTapOpenPaaS {
    OPListViewController *vc = [[OPListViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)onTapGI {
    GIQuickStartViewController *vc = [[GIQuickStartViewController alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

@end
