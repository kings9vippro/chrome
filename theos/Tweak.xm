#import <UIKit/UIKit.h>
#import "ChromeTabBarStyler.h"

// Keep Spotify's own UITabBarController and item selection logic.
// Only change the presentation frame to a floating Telegram-style pill.
%hook UITabBarController

- (void)viewDidLayoutSubviews {
    %orig;

    if (!self.isViewLoaded || self.view.window == nil) return;

    UITabBar *bar = self.tabBar;
    UIView *host = self.view;
    if (!bar || !host || CGRectIsEmpty(host.bounds)) return;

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
