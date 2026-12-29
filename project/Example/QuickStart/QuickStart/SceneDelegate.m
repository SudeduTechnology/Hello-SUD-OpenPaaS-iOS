//
//  SceneDelegate.m
//  QuickStart
//

#import "SceneDelegate.h"
#import "SUDNavigationController.h"
#import "ViewController.h"
#import "SUDDemoLanguageManager.h"

@implementation SceneDelegate

- (void)scene:(UIScene *)scene willConnectToSession:(UISceneSession *)session options:(UISceneConnectionOptions *)connectionOptions {
    [[SUDDemoLanguageManager sharedManager] restoreApplicationLanguage];
    if (![scene isKindOfClass:[UIWindowScene class]]) {
        return;
    }
    UIWindowScene *windowScene = (UIWindowScene *)scene;
    UIWindow *window = [[UIWindow alloc] initWithWindowScene:windowScene];
    ViewController *rootVC = [[ViewController alloc] init];
    SUDNavigationController *nav = [[SUDNavigationController alloc] initWithRootViewController:rootVC];
    window.rootViewController = nav;
    window.backgroundColor = [UIColor whiteColor];
    self.window = window;
    [window makeKeyAndVisible];
}

@end
