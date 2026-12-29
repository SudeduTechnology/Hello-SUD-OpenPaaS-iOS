//
//  SUDLanguageSettingsViewController.m
//  QuickStart
//

#import "SUDLanguageSettingsViewController.h"
#import <Masonry/Masonry.h>
#import "SUDDemoLanguageManager.h"

static NSString * const kLanguageCellID = @"SUDLanguageCell";

@interface SUDLanguageSettingsViewController () <UITableViewDelegate, UITableViewDataSource, UITextFieldDelegate>
@property (nonatomic, strong) UIButton *backButton;
@property (nonatomic, strong) UILabel *titleLabel;
@property (nonatomic, strong) UILabel *noticeLabel;
@property (nonatomic, strong) UIButton *customCheckButton;
@property (nonatomic, strong) UITextField *customTextField;
@property (nonatomic, strong) UILabel *errorLabel;
@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, copy) NSArray<NSString *> *labels;
@end

@implementation SUDLanguageSettingsViewController

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor whiteColor];
    [self setupUI];
    [self refreshLocalizedUI];
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(handleLanguageChanged)
                                                 name:SUDDemoLanguageDidChangeNotification
                                               object:nil];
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
        make.height.mas_equalTo(56);
    }];

    self.backButton = [UIButton buttonWithType:UIButtonTypeSystem];
    self.backButton.titleLabel.font = [UIFont systemFontOfSize:16];
    [self.backButton setTitleColor:[UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0] forState:UIControlStateNormal];
    [self.backButton addTarget:self action:@selector(onTapBack) forControlEvents:UIControlEventTouchUpInside];
    [topBar addSubview:self.backButton];
    [self.backButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.top.bottom.equalTo(topBar);
        make.width.mas_greaterThanOrEqualTo(64);
    }];

    self.titleLabel = [[UILabel alloc] init];
    self.titleLabel.font = [UIFont boldSystemFontOfSize:18];
    self.titleLabel.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
    self.titleLabel.textAlignment = NSTextAlignmentCenter;
    [topBar addSubview:self.titleLabel];
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(topBar);
        make.leading.greaterThanOrEqualTo(self.backButton.mas_trailing).offset(8);
        make.trailing.lessThanOrEqualTo(topBar).offset(-64);
    }];

    self.noticeLabel = [[UILabel alloc] init];
    self.noticeLabel.font = [UIFont systemFontOfSize:14];
    self.noticeLabel.textColor = [UIColor colorWithRed:0x66/255.0 green:0x66/255.0 blue:0x66/255.0 alpha:1.0];
    self.noticeLabel.numberOfLines = 0;
    [self.view addSubview:self.noticeLabel];
    [self.noticeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(topBar.mas_bottom).offset(12);
        make.leading.equalTo(self.view).offset(20);
        make.trailing.equalTo(self.view).offset(-20);
    }];

    UIView *customRow = [[UIView alloc] init];
    [self.view addSubview:customRow];
    [customRow mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.noticeLabel.mas_bottom).offset(12);
        make.leading.equalTo(self.view).offset(16);
        make.trailing.equalTo(self.view).offset(-16);
        make.height.mas_equalTo(48);
    }];

    self.customCheckButton = [UIButton buttonWithType:UIButtonTypeCustom];
    self.customCheckButton.titleLabel.font = [UIFont systemFontOfSize:15];
    [self.customCheckButton setTitleColor:[UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0] forState:UIControlStateNormal];
    self.customCheckButton.tintColor = [UIColor colorWithRed:0x62/255.0 green:0x00/255.0 blue:0xEE/255.0 alpha:1.0];
    [self.customCheckButton setImage:[UIImage systemImageNamed:@"square"] forState:UIControlStateNormal];
    [self.customCheckButton setImage:[UIImage systemImageNamed:@"checkmark.square.fill"] forState:UIControlStateSelected];
    self.customCheckButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeading;
    [self.customCheckButton setTitleEdgeInsets:UIEdgeInsetsMake(0, 6, 0, -6)];
    [self.customCheckButton setContentEdgeInsets:UIEdgeInsetsMake(0, 0, 0, 10)];
    [self.customCheckButton setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [self.customCheckButton addTarget:self action:@selector(onTapCustomCheck) forControlEvents:UIControlEventTouchUpInside];
    [customRow addSubview:self.customCheckButton];
    [self.customCheckButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.centerY.equalTo(customRow);
        make.height.mas_equalTo(44);
    }];

    self.customTextField = [[UITextField alloc] init];
    self.customTextField.font = [UIFont systemFontOfSize:15];
    self.customTextField.textColor = [UIColor blackColor];
    self.customTextField.borderStyle = UITextBorderStyleRoundedRect;
    self.customTextField.autocorrectionType = UITextAutocorrectionTypeNo;
    self.customTextField.autocapitalizationType = UITextAutocapitalizationTypeNone;
    self.customTextField.returnKeyType = UIReturnKeyDone;
    self.customTextField.clearButtonMode = UITextFieldViewModeWhileEditing;
    self.customTextField.delegate = self;
    self.customTextField.text = [[SUDDemoLanguageManager sharedManager] customLanguageTag];
    [customRow addSubview:self.customTextField];
    [self.customTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.leading.equalTo(self.customCheckButton.mas_trailing).offset(8);
        make.trailing.centerY.equalTo(customRow);
        make.height.mas_equalTo(40);
    }];

    self.errorLabel = [[UILabel alloc] init];
    self.errorLabel.font = [UIFont systemFontOfSize:12];
    self.errorLabel.textColor = [UIColor systemRedColor];
    self.errorLabel.numberOfLines = 0;
    self.errorLabel.hidden = YES;
    [self.view addSubview:self.errorLabel];
    [self.errorLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(customRow.mas_bottom).offset(4);
        make.leading.equalTo(self.view).offset(20);
        make.trailing.equalTo(self.view).offset(-20);
    }];

    self.tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.tableView.delegate = self;
    self.tableView.dataSource = self;
    self.tableView.separatorColor = [UIColor colorWithRed:0xEE/255.0 green:0xEE/255.0 blue:0xEE/255.0 alpha:1.0];
    self.tableView.tableFooterView = [[UIView alloc] init];
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.tableView registerClass:[UITableViewCell class] forCellReuseIdentifier:kLanguageCellID];
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.errorLabel.mas_bottom).offset(8);
        make.leading.trailing.bottom.equalTo(self.view);
    }];
}

- (void)refreshLocalizedUI {
    SUDDemoLanguageManager *manager = [SUDDemoLanguageManager sharedManager];
    [self.backButton setTitle:SUDLocalizedString(@"common_back") forState:UIControlStateNormal];
    self.titleLabel.text = SUDLocalizedString(@"sud_gi_language_title");
    self.noticeLabel.text = SUDLocalizedString(@"sud_gi_language_notice");
    [self.customCheckButton setTitle:SUDLocalizedString(@"sud_gi_language_custom") forState:UIControlStateNormal];
    self.customTextField.placeholder = SUDLocalizedString(@"sud_gi_language_custom_hint");
    self.labels = [manager builtInDisplayLabels];
    self.customCheckButton.selected = ([manager selectedIndex] < 0);
    [self.tableView reloadData];
}

- (void)handleLanguageChanged {
    [self refreshLocalizedUI];
}

- (void)onTapBack {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)onTapCustomCheck {
    [self.view endEditing:YES];
    NSString *tag = self.customTextField.text ?: @"";
    NSError *error = nil;
    BOOL ok = [[SUDDemoLanguageManager sharedManager] selectCustomLanguage:tag error:&error];
    if (!ok) {
        self.customCheckButton.selected = ([[SUDDemoLanguageManager sharedManager] selectedIndex] < 0);
        self.errorLabel.text = error.localizedDescription;
        self.errorLabel.hidden = NO;
        return;
    }
    self.errorLabel.text = nil;
    self.errorLabel.hidden = YES;
    [self refreshLocalizedUI];
}

#pragma mark - UITextFieldDelegate

- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [self onTapCustomCheck];
    return YES;
}

#pragma mark - UITableViewDataSource & UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.labels.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:kLanguageCellID forIndexPath:indexPath];
    cell.textLabel.text = self.labels[indexPath.row];
    cell.textLabel.font = [UIFont systemFontOfSize:16];
    cell.textLabel.textColor = [UIColor colorWithRed:0x13/255.0 green:0x14/255.0 blue:0x1A/255.0 alpha:1.0];
    cell.tintColor = [UIColor colorWithRed:0x62/255.0 green:0x00/255.0 blue:0xEE/255.0 alpha:1.0];
    NSInteger selected = [[SUDDemoLanguageManager sharedManager] selectedIndex];
    cell.accessoryType = (selected == indexPath.row) ? UITableViewCellAccessoryCheckmark : UITableViewCellAccessoryNone;
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    [self.view endEditing:YES];
    self.errorLabel.text = nil;
    self.errorLabel.hidden = YES;
    [[SUDDemoLanguageManager sharedManager] selectLanguageAtIndex:indexPath.row];
    [self refreshLocalizedUI];
}

@end
