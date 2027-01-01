#import "ChromeTabBarStyler.h"

@implementation ChromeTabBarStyler

+ (void)applyToTabBar:(UITabBar *)tabBar {
    if (!tabBar || !NSThread.isMainThread) return;

    static UITabBarAppearance *appearance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        appearance = [UITabBarAppearance new];
        [appearance configureWithTransparentBackground];
        appearance.backgroundEffect = [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial];
        appearance.backgroundColor = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
            if (UIAccessibilityIsReduceTransparencyEnabled()) {
                return traits.userInterfaceStyle == UIUserInterfaceStyleDark ? UIColor.blackColor : UIColor.systemBackgroundColor;
            }
            return traits.userInterfaceStyle == UIUserInterfaceStyleDark
                ? [UIColor colorWithWhite:0.08 alpha:0.88]
                : [UIColor colorWithWhite:1.0 alpha:0.90];
        }];
        appearance.shadowColor = UIColor.clearColor;
    });

    UIColor *active = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        return traits.userInterfaceStyle == UIUserInterfaceStyleDark
            ? [UIColor colorWithRed:0.48 green:0.72 blue:1.0 alpha:1.0]
            : [UIColor colorWithRed:0.08 green:0.39 blue:0.82 alpha:1.0];
    }];
    UIColor *inactive = [UIColor secondaryLabelColor];
    NSArray<UITabBarItemAppearance *> *itemAppearances = @[
        appearance.stackedLayoutAppearance,
        appearance.inlineLayoutAppearance,
        appearance.compactInlineLayoutAppearance
    ];
    for (UITabBarItemAppearance *item in itemAppearances) {
        item.normal.iconColor = inactive;
        item.normal.titleTextAttributes = @{NSForegroundColorAttributeName: inactive};
        item.selected.iconColor = active;
        item.selected.titleTextAttributes = @{NSForegroundColorAttributeName: active, NSFontAttributeName: [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1]};
    }

    tabBar.standardAppearance = appearance;
    if (@available(iOS 15.0, *)) tabBar.scrollEdgeAppearance = appearance;
    tabBar.tintColor = active;
    tabBar.unselectedItemTintColor = inactive;
    tabBar.translucent = YES;
    tabBar.layer.cornerRadius = 20.0;
    tabBar.layer.cornerCurve = kCACornerCurveContinuous;
    tabBar.layer.masksToBounds = YES;
    tabBar.clipsToBounds = YES;
}

@end
