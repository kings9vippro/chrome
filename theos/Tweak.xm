#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "ChromeTabBarStyler.h"

static const void *ChromeTabSwipeRecognizerKey = &ChromeTabSwipeRecognizerKey;
static const void *ChromeTabItemConfiguredKey = &ChromeTabItemConfiguredKey;

@interface UITabBarController (ChromeNavigation)
- (void)chrome_handleTabSwipe:(UISwipeGestureRecognizer *)recognizer;
@end

@implementation UITabBarController (ChromeNavigation)

- (void)chrome_handleTabSwipe:(UISwipeGestureRecognizer *)recognizer {
    if (recognizer.state != UIGestureRecognizerStateRecognized) return;
    NSArray<UIViewController *> *controllers = self.viewControllers;
    if (controllers.count != 4) return;

    NSInteger nextIndex = (NSInteger)self.selectedIndex;
    if (recognizer.direction == UISwipeGestureRecognizerDirectionLeft) {
        nextIndex = MIN((NSInteger)controllers.count - 1, nextIndex + 1);
    } else if (recognizer.direction == UISwipeGestureRecognizerDirectionRight) {
        nextIndex = MAX(0, nextIndex - 1);
    }
    if (nextIndex >= 0 && nextIndex < (NSInteger)controllers.count && nextIndex != (NSInteger)self.selectedIndex) {
        self.selectedIndex = (NSUInteger)nextIndex;
    }
}

@end

static void ChromeConfigureFourTabItems(UITabBarController *controller) {
    NSArray<UITabBarItem *> *items = controller.tabBar.items;
    if (items.count != 4) return;

    NSArray<NSString *> *titles = @[@"Trang chủ", @"Tìm kiếm", @"Thư viện", @"Tạo"];
    NSArray<NSString *> *normalSymbols = @[@"house", @"magnifyingglass", @"books.vertical", @"plus.square"];
    NSArray<NSString *> *selectedSymbols = @[@"house.fill", @"magnifyingglass", @"books.vertical.fill", @"plus.square.fill"];

    UIImageSymbolConfiguration *configuration =
        [UIImageSymbolConfiguration configurationWithPointSize:19.0 weight:UIImageSymbolWeight.medium scale:UIImageSymbolScale.medium];

    [items enumerateObjectsUsingBlock:^(UITabBarItem *item, NSUInteger index, BOOL *stop) {
        if (objc_getAssociatedObject(item, ChromeTabItemConfiguredKey)) return;

        UIImage *normal = [UIImage systemImageNamed:normalSymbols[index] withConfiguration:configuration];
        UIImage *selected = [UIImage systemImageNamed:selectedSymbols[index] withConfiguration:configuration];
        item.title = titles[index];
        if (normal) item.image = [normal imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        if (selected) item.selectedImage = [selected imageWithRenderingMode:UIImageRenderingModeAlwaysTemplate];
        item.accessibilityLabel = titles[index];
        objc_setAssociatedObject(item, ChromeTabItemConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }];
}

static void ChromeInstallTabSwipe(UITabBarController *controller) {
    if (objc_getAssociatedObject(controller, ChromeTabSwipeRecognizerKey)) return;
    UISwipeGestureRecognizer *left = [[UISwipeGestureRecognizer alloc]
        initWithTarget:controller action:@selector(chrome_handleTabSwipe:)];
    left.direction = UISwipeGestureRecognizerDirectionLeft;
    left.cancelsTouchesInView = NO;
    left.delaysTouchesBegan = NO;
    left.delaysTouchesEnded = NO;
    [controller.tabBar addGestureRecognizer:left];

    UISwipeGestureRecognizer *right = [[UISwipeGestureRecognizer alloc]
        initWithTarget:controller action:@selector(chrome_handleTabSwipe:)];
    right.direction = UISwipeGestureRecognizerDirectionRight;
    right.cancelsTouchesInView = NO;
    right.delaysTouchesBegan = NO;
    right.delaysTouchesEnded = NO;
    [controller.tabBar addGestureRecognizer:right];

    objc_setAssociatedObject(controller, ChromeTabSwipeRecognizerKey, @[left, right], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

// Preserve Spotify's native controller and its navigation stacks.
// Apply the four-tab labels/icons only when the host exposes exactly four items.
%hook UITabBarController

- (void)viewDidLayoutSubviews {
    %orig;

    if (!self.isViewLoaded || self.view.window == nil) return;

    UITabBar *bar = self.tabBar;
    UIView *host = self.view;
    if (!bar || !host || CGRectIsEmpty(host.bounds)) return;

    ChromeConfigureFourTabItems(self);
    ChromeInstallTabSwipe(self);

    UIEdgeInsets safeInsets = host.safeAreaInsets;
    CGFloat horizontalInset = 14.0;
    CGFloat barHeight = 72.0;
    CGFloat bottomGap = 8.0;
    CGFloat bottomSafeArea = MAX(safeInsets.bottom, 16.0);

    CGRect targetFrame = CGRectMake(
        horizontalInset,
        CGRectGetHeight(host.bounds) - bottomSafeArea - barHeight - bottomGap,
        MAX(0.0, CGRectGetWidth(host.bounds) - horizontalInset * 2.0),
        barHeight
    );

    if (!CGRectEqualToRect(bar.frame, targetFrame)) {
        bar.frame = targetFrame;
    }

    [ChromeTabBarStyler applyToTabBar:bar];
}

%end
