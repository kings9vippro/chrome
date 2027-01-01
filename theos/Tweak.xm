#import <UIKit/UIKit.h>
#import "ChromeTabBarStyler.h"

// Keep the host's own navigation controller and tab selection logic intact.
// This hook only styles the existing UIKit tab bar; it does not replace Spotify's
// navigation data source or call private Spotify selectors.
%hook UITabBarController

- (void)viewDidLayoutSubviews {
    %orig;
    if (self.isViewLoaded && self.view.window != nil) {
        [ChromeTabBarStyler applyToTabBar:self.tabBar];
    }
}

%end
