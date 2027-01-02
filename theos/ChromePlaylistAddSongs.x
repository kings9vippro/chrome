// Chrome's small visual adapter for Spotify's native Add songs flow.
// The tap target and Spotify's native playlist mutation remain untouched.
#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#import <math.h>

static const void *ChromePlaylistAddGlassKey = &ChromePlaylistAddGlassKey;
static const void *ChromePlaylistSearchGlassKey = &ChromePlaylistSearchGlassKey;
static const void *ChromePlaylistAccessibilityObserverKey = &ChromePlaylistAccessibilityObserverKey;

@interface ChromePlaylistAccessibilityObserver : NSObject
@property (nonatomic, strong) id token;
@end

@implementation ChromePlaylistAccessibilityObserver
- (void)dealloc {
    if (self.token) {
        [NSNotificationCenter.defaultCenter removeObserver:self.token];
    }
}
@end

static void ChromeObserveGlassAccessibility(UIView *host, UIVisualEffectView *glass) {
    __weak UIView *weakHost = host;
    __weak UIVisualEffectView *weakGlass = glass;
    ChromePlaylistAccessibilityObserver *observer = [ChromePlaylistAccessibilityObserver new];
    observer.token = [NSNotificationCenter.defaultCenter
        addObserverForName:UIAccessibilityReduceTransparencyStatusDidChangeNotification
        object:nil
        queue:NSOperationQueue.mainQueue
        usingBlock:^(NSNotification *notification) {
            UIView *strongHost = weakHost;
            UIVisualEffectView *strongGlass = weakGlass;
            if (!strongHost || !strongGlass) return;
            BOOL reduceTransparency = UIAccessibilityIsReduceTransparencyEnabled();
            strongGlass.effect = reduceTransparency
                ? nil
                : [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial];
            strongHost.backgroundColor = reduceTransparency
                ? UIColor.secondarySystemBackgroundColor
                : UIColor.clearColor;
        }];
    objc_setAssociatedObject(host, ChromePlaylistAccessibilityObserverKey, observer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

static UIView *ChromeFindAddBox(UIView *root, NSUInteger depth) {
    if (depth > 6) return nil;
    for (UIView *child in root.subviews) {
        if (fabs(child.bounds.size.width - 48.0) <= 2.0 &&
            fabs(child.bounds.size.height - 48.0) <= 2.0) {
            for (UIView *box in child.subviews) {
                if ([box isMemberOfClass:UIView.class] &&
                    fabs(box.bounds.size.width - child.bounds.size.width) <= 2.0 &&
                    fabs(box.bounds.size.height - child.bounds.size.height) <= 2.0) return box;
            }
        }
        UIView *nested = ChromeFindAddBox(child, depth + 1);
        if (nested) return nested;
    }
    return nil;
}

static void ChromeStylePlaylistAddButton(UIView *row) {
    if (!row.window) return;
    UIView *box = ChromeFindAddBox(row, 0);
    if (!box || objc_getAssociatedObject(box, ChromePlaylistAddGlassKey)) return;

    BOOL reduceTransparency = UIAccessibilityIsReduceTransparencyEnabled();
    box.backgroundColor = reduceTransparency ? UIColor.secondarySystemBackgroundColor : UIColor.clearColor;
    box.layer.cornerRadius = 13.0;
    box.layer.cornerCurve = kCACornerCurveContinuous;
    box.layer.borderWidth = 0.7;
    box.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.18].CGColor;
    box.layer.shadowColor = [UIColor colorWithRed:0.55 green:0.82 blue:1.0 alpha:1.0].CGColor;
    box.layer.shadowOpacity = 0.16;
    box.layer.shadowRadius = 8.0;
    box.layer.shadowOffset = CGSizeMake(0, 3);
    UIVisualEffectView *glass = [[UIVisualEffectView alloc] initWithEffect:
        (reduceTransparency ? nil : [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial])];
    glass.frame = box.bounds;
    glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    glass.userInteractionEnabled = NO;
    glass.layer.cornerRadius = 13.0;
    glass.layer.cornerCurve = kCACornerCurveContinuous;
    glass.clipsToBounds = YES;
    [box insertSubview:glass atIndex:0];
    objc_setAssociatedObject(box, ChromePlaylistAddGlassKey, glass, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    ChromeObserveGlassAccessibility(box, glass);
}

static void ChromeStyleAddSongsSearchBar(UIView *bar) {
    if (!bar.window || objc_getAssociatedObject(bar, ChromePlaylistSearchGlassKey)) return;
    BOOL reduceTransparency = UIAccessibilityIsReduceTransparencyEnabled();
    bar.backgroundColor = reduceTransparency ? UIColor.secondarySystemBackgroundColor : UIColor.clearColor;
    bar.layer.cornerRadius = CGRectGetHeight(bar.bounds) * 0.5;
    bar.layer.cornerCurve = kCACornerCurveContinuous;
    bar.clipsToBounds = YES;
    UIVisualEffectView *glass = [[UIVisualEffectView alloc] initWithEffect:
        (reduceTransparency ? nil : [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemThinMaterial])];
    glass.frame = bar.bounds;
    glass.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    glass.userInteractionEnabled = NO;
    glass.layer.cornerRadius = CGRectGetHeight(bar.bounds) * 0.5;
    glass.clipsToBounds = YES;
    [bar insertSubview:glass atIndex:0];
    objc_setAssociatedObject(bar, ChromePlaylistSearchGlassKey, glass, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    ChromeObserveGlassAccessibility(bar, glass);
}

%hook UIView
- (void)layoutSubviews {
    %orig;
    NSString *identifier = self.accessibilityIdentifier;
    if ([identifier isEqualToString:@"PlaylistCuration.AddButton"] ||
        ([identifier isEqualToString:@"Components.UI.AddMediaRow"] &&
         [self.accessibilityLabel isEqualToString:@"Add songs"])) {
        ChromeStylePlaylistAddButton(self);
    } else if ([identifier isEqualToString:@"AssistedCuration.SearchBar"]) {
        ChromeStyleAddSongsSearchBar(self);
    }
}
%end
