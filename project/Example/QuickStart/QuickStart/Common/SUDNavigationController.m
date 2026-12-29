//
//  SUDNavigationController.m
//  QuickStart
//

#import "SUDNavigationController.h"

@implementation SUDNavigationController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.navigationBarHidden = YES;
}

- (BOOL)shouldAutorotate {
    return self.topViewController ? [self.topViewController shouldAutorotate] : NO;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return self.topViewController ? [self.topViewController supportedInterfaceOrientations] : UIInterfaceOrientationMaskPortrait;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return self.topViewController ? [self.topViewController preferredInterfaceOrientationForPresentation] : UIInterfaceOrientationPortrait;
}

- (UIViewController *)childViewControllerForStatusBarStyle {
    return self.topViewController;
}

- (UIViewController *)childViewControllerForStatusBarHidden {
    return self.topViewController;
}

@end
