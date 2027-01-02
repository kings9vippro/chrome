#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import "ChromeTabBarStyler.h"
#import "ChromeTabGlyphView.h"
#import "ChromeBuildIdentity.h"
#import "../Sources/ChromeCore/Audio/ChromeAudioSessionMonitor.hpp"

%ctor {
    @autoreleasepool {
        NSLog(@"[%@] %@ — %@", CHROME_PRODUCT_NAME, CHROME_DEVELOPER_CREDIT, CHROME_BUILD_CHANNEL);
        dispatch_async(dispatch_get_main_queue(), ^{
            chrome::audio::startAudioSessionMonitoring();
        });
    }
}


static const void *ChromeTabSwipeRecognizerKey = &ChromeTabSwipeRecognizerKey;
static const void *ChromeTabSwipeCoordinatorKey = &ChromeTabSwipeCoordinatorKey;
static const void *ChromeTabItemConfiguredKey = &ChromeTabItemConfiguredKey;
static const void *ChromeTabGlyphViewsKey = &ChromeTabGlyphViewsKey;
static const void *ChromeLastGlyphIndexKey = &ChromeLastGlyphIndexKey;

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
    static UIImage *transparentImage;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        UIGraphicsBeginImageContextWithOptions(CGSizeMake(1.0, 1.0), NO, 1.0);
        transparentImage = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    });

    [items enumerateObjectsUsingBlock:^(UITabBarItem *item, NSUInteger index, BOOL *stop) {
        if (objc_getAssociatedObject(item, ChromeTabItemConfiguredKey)) return;
        item.title = titles[index];
        item.image = [transparentImage imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        item.selectedImage = [transparentImage imageWithRenderingMode:UIImageRenderingModeAlwaysOriginal];
        item.accessibilityLabel = titles[index];
        objc_setAssociatedObject(item, ChromeTabItemConfiguredKey, @YES, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }];
}

static void ChromeUpdateTabGlyphs(UITabBar *bar) {
    NSArray<UITabBarItem *> *items = bar.items;
    if (items.count != 4) return;

    NSMutableArray<ChromeTabGlyphView *> *glyphs = objc_getAssociatedObject(bar, ChromeTabGlyphViewsKey);
    if (!glyphs || glyphs.count != 4) {
        [glyphs makeObjectsPerformSelector:@selector(removeFromSuperview)];
        glyphs = [NSMutableArray arrayWithCapacity:4];
        for (NSUInteger i = 0; i < 4; i++) {
            ChromeTabGlyphView *glyph = [[ChromeTabGlyphView alloc] initWithKind:(ChromeTabGlyphKind)i];
            glyph.frame = CGRectMake(0, 0, 28, 28);
            [bar addSubview:glyph];
            [glyphs addObject:glyph];
        }
        objc_setAssociatedObject(bar, ChromeTabGlyphViewsKey, glyphs, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        objc_setAssociatedObject(bar, ChromeLastGlyphIndexKey, @(-1), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }

    CGFloat slotWidth = CGRectGetWidth(bar.bounds) / 4.0;
    for (NSUInteger i = 0; i < glyphs.count; i++) {
        ChromeTabGlyphView *glyph = glyphs[i];
        glyph.frame = CGRectMake(slotWidth * ((CGFloat)i + 0.5) - 14.0, 7.0, 28.0, 28.0);
        [bar bringSubviewToFront:glyph];
    }

    NSInteger selected = (NSInteger)[items indexOfObjectIdenticalTo:bar.selectedItem];
    if (selected < 0 || selected >= 4) selected = 0;
    NSInteger previous = [objc_getAssociatedObject(bar, ChromeLastGlyphIndexKey) integerValue];
    if (previous == selected) return;
    for (NSUInteger i = 0; i < glyphs.count; i++) {
        [glyphs[i] setSelected:((NSInteger)i == selected) animated:(previous >= 0)];
    }
    objc_setAssociatedObject(bar, ChromeLastGlyphIndexKey, @(selected), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

@interface ChromeTabSwipeCoordinator : NSObject <UIGestureRecognizerDelegate>
@property (nonatomic, weak) UITabBarController *controller;
@end

@implementation ChromeTabSwipeCoordinator

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    UITabBarController *controller = self.controller;
    UIView *view = touch.view;
    while (view) {
        if (view == controller.tabBar) return NO;
        if ([view isKindOfClass:UIScrollView.class]) {
            UIScrollView *scrollView = (UIScrollView *)view;
            CGFloat horizontalOverflow = scrollView.contentSize.width - scrollView.bounds.size.width;
            if (horizontalOverflow > 8.0 && scrollView.scrollEnabled) return NO;
        }
        view = view.superview;
    }
    return YES;
}

@end

static void ChromeInstallTabSwipe(UITabBarController *controller) {
    if (objc_getAssociatedObject(controller, ChromeTabSwipeRecognizerKey)) return;
    ChromeTabSwipeCoordinator *coordinator = [ChromeTabSwipeCoordinator new];
    coordinator.controller = controller;

    UISwipeGestureRecognizer *left = [[UISwipeGestureRecognizer alloc]
        initWithTarget:controller action:@selector(chrome_handleTabSwipe:)];
    left.direction = UISwipeGestureRecognizerDirectionLeft;
    left.cancelsTouchesInView = NO;
    left.delaysTouchesBegan = NO;
    left.delaysTouchesEnded = NO;
    left.delegate = coordinator;
    [controller.view addGestureRecognizer:left];

    UISwipeGestureRecognizer *right = [[UISwipeGestureRecognizer alloc]
        initWithTarget:controller action:@selector(chrome_handleTabSwipe:)];
    right.direction = UISwipeGestureRecognizerDirectionRight;
    right.cancelsTouchesInView = NO;
    right.delaysTouchesBegan = NO;
    right.delaysTouchesEnded = NO;
    right.delegate = coordinator;
    [controller.view addGestureRecognizer:right];

    objc_setAssociatedObject(controller, ChromeTabSwipeCoordinatorKey, coordinator, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    objc_setAssociatedObject(controller, ChromeTabSwipeRecognizerKey, @[left, right], OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

// Keep custom vector glyphs and the snow capsule synchronized with selection changes,
// even when UIKit changes the selected item without triggering a controller layout pass.
%hook UITabBar

- (void)setSelectedItem:(UITabBarItem *)selectedItem {
    %orig;
    __weak UITabBar *weakBar = self;
    dispatch_async(dispatch_get_main_queue(), ^{
        UITabBar *bar = weakBar;
        if (!bar || !bar.window) return;
        [ChromeTabBarStyler applyToTabBar:bar];
        ChromeUpdateTabGlyphs(bar);
    });
}

%end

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
    CGFloat maximumBarWidth = 560.0;
    CGFloat availableWidth = MAX(0.0, CGRectGetWidth(host.bounds) - horizontalInset * 2.0);
    CGFloat barWidth = MIN(maximumBarWidth, availableWidth);
    CGFloat barX = (CGRectGetWidth(host.bounds) - barWidth) * 0.5;
    CGFloat barHeight = 72.0;
    CGFloat bottomGap = 8.0;
    CGFloat bottomSafeArea = MAX(safeInsets.bottom, 16.0);

    // Keep the pill edge-inset on iPhone, but constrain it to a centered
    // compact surface on iPad and wide split-view layouts.
    CGRect targetFrame = CGRectMake(
        barX,
        CGRectGetHeight(host.bounds) - bottomSafeArea - barHeight - bottomGap,
        barWidth,
        barHeight
    );

    if (!CGRectEqualToRect(bar.frame, targetFrame)) {
        bar.frame = targetFrame;
    }

    [ChromeTabBarStyler applyToTabBar:bar];
    ChromeUpdateTabGlyphs(bar);
}

%end
