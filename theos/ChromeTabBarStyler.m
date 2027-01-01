#import "ChromeTabBarStyler.h"
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <math.h>

static const void *ChromeNeonBorderKey = &ChromeNeonBorderKey;
static const void *ChromeNeonGlowKey = &ChromeNeonGlowKey;
static const void *ChromeLastSelectedItemKey = &ChromeLastSelectedItemKey;

@interface ChromeTabBarStyler ()
+ (void)updateNeonOutlineForTabBar:(UITabBar *)tabBar;
+ (void)animateSelectionIfNeededForTabBar:(UITabBar *)tabBar;
@end

@implementation ChromeTabBarStyler

+ (UIColor *)neonCyanForTraits:(UITraitCollection *)traits {
    return traits.userInterfaceStyle == UIUserInterfaceStyleDark
        ? [UIColor colorWithRed:0.25 green:0.88 blue:1.0 alpha:1.0]
        : [UIColor colorWithRed:0.05 green:0.48 blue:0.72 alpha:1.0];
}

+ (UIColor *)neonVioletForTraits:(UITraitCollection *)traits {
    return traits.userInterfaceStyle == UIUserInterfaceStyleDark
        ? [UIColor colorWithRed:0.56 green:0.42 blue:1.0 alpha:1.0]
        : [UIColor colorWithRed:0.36 green:0.27 blue:0.78 alpha:1.0];
}

+ (UIColor *)neonPinkForTraits:(UITraitCollection *)traits {
    return traits.userInterfaceStyle == UIUserInterfaceStyleDark
        ? [UIColor colorWithRed:1.0 green:0.28 blue:0.68 alpha:1.0]
        : [UIColor colorWithRed:0.72 green:0.12 blue:0.43 alpha:1.0];
}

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
                return traits.userInterfaceStyle == UIUserInterfaceStyleDark
                    ? UIColor.blackColor : UIColor.systemBackgroundColor;
            }
            return traits.userInterfaceStyle == UIUserInterfaceStyleDark
                ? [UIColor colorWithWhite:0.055 alpha:0.90]
                : [UIColor colorWithWhite:0.97 alpha:0.92];
        }];
        appearance.shadowColor = UIColor.clearColor;
    });

    UIColor *active = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        return [self neonCyanForTraits:traits];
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
        item.selected.titleTextAttributes = @{
            NSForegroundColorAttributeName: active,
            NSFontAttributeName: [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1]
        };
    }

    tabBar.standardAppearance = appearance;
    if (@available(iOS 15.0, *)) tabBar.scrollEdgeAppearance = appearance;
    tabBar.tintColor = active;
    tabBar.unselectedItemTintColor = inactive;
    tabBar.translucent = YES;
    tabBar.layer.cornerRadius = 20.0;
    tabBar.layer.cornerCurve = kCACornerCurveContinuous;
    // Keep the glow visible outside the bar; the border itself is clipped by its own mask.
    tabBar.layer.masksToBounds = NO;
    tabBar.clipsToBounds = NO;

    [self updateNeonOutlineForTabBar:tabBar];
    [self animateSelectionIfNeededForTabBar:tabBar];
}

+ (void)updateNeonOutlineForTabBar:(UITabBar *)tabBar {
    CAGradientLayer *border = objc_getAssociatedObject(tabBar, ChromeNeonBorderKey);
    CAShapeLayer *glow = objc_getAssociatedObject(tabBar, ChromeNeonGlowKey);
    if (!border) {
        border = [CAGradientLayer layer];
        border.name = @"Chrome.NeonGradientOutline";
        border.startPoint = CGPointMake(0.0, 0.15);
        border.endPoint = CGPointMake(1.0, 0.85);

        CAShapeLayer *mask = [CAShapeLayer layer];
        mask.fillColor = UIColor.clearColor.CGColor;
        mask.strokeColor = UIColor.whiteColor.CGColor;
        mask.lineWidth = 1.35;
        border.mask = mask;
        [tabBar.layer addSublayer:border];
        objc_setAssociatedObject(tabBar, ChromeNeonBorderKey, border, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        glow = [CAShapeLayer layer];
        glow.name = @"Chrome.NeonOutlineGlow";
        glow.fillColor = UIColor.clearColor.CGColor;
        glow.lineWidth = 1.15;
        glow.shadowOffset = CGSizeZero;
        glow.shadowRadius = 8.0;
        glow.shadowOpacity = 0.58;
        [tabBar.layer insertSublayer:glow below:border];
        objc_setAssociatedObject(tabBar, ChromeNeonGlowKey, glow, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

        CABasicAnimation *flow = [CABasicAnimation animationWithKeyPath:@"locations"];
        flow.fromValue = @[@0.0, @0.28, @0.72, @1.0];
        flow.toValue = @[@0.18, @0.48, @0.78, @1.0];
        flow.duration = 3.8;
        flow.repeatCount = HUGE_VALF;
        flow.autoreverses = YES;
        flow.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        [border addAnimation:flow forKey:@"Chrome.NeonGradientFlow"];
    }

    CGRect bounds = tabBar.bounds;
    border.frame = bounds;
    glow.frame = bounds;
    CGRect outlineRect = CGRectInset(bounds, 1.25, 1.25);
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:outlineRect
                                                   cornerRadius:MAX(12.0, tabBar.layer.cornerRadius - 1.0)];
    CAShapeLayer *mask = (CAShapeLayer *)border.mask;
    mask.frame = border.bounds;
    mask.path = path.CGPath;
    glow.path = path.CGPath;

    UIColor *cyan = [self neonCyanForTraits:tabBar.traitCollection];
    UIColor *violet = [self neonVioletForTraits:tabBar.traitCollection];
    UIColor *pink = [self neonPinkForTraits:tabBar.traitCollection];
    border.colors = @[(id)cyan.CGColor, (id)violet.CGColor, (id)pink.CGColor, (id)cyan.CGColor];
    glow.strokeColor = cyan.CGColor;
    glow.shadowColor = cyan.CGColor;
    glow.opacity = UIAccessibilityIsReduceTransparencyEnabled() ? 0.35 : 0.82;

    if (UIAccessibilityIsReduceMotionEnabled()) {
        [border removeAnimationForKey:@"Chrome.NeonGradientFlow"];
    } else if (![border animationForKey:@"Chrome.NeonGradientFlow"]) {
        CABasicAnimation *flow = [CABasicAnimation animationWithKeyPath:@"locations"];
        flow.fromValue = @[@0.0, @0.28, @0.72, @1.0];
        flow.toValue = @[@0.18, @0.48, @0.78, @1.0];
        flow.duration = 3.8;
        flow.repeatCount = HUGE_VALF;
        flow.autoreverses = YES;
        flow.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
        [border addAnimation:flow forKey:@"Chrome.NeonGradientFlow"];
    }
}

+ (void)collectImageViewsInView:(UIView *)view into:(NSMutableArray<UIImageView *> *)result {
    for (UIView *child in view.subviews) {
        if ([child isKindOfClass:UIImageView.class] && ((UIImageView *)child).image) {
            [result addObject:(UIImageView *)child];
        }
        [self collectImageViewsInView:child into:result];
    }
}

+ (void)animateSelectionIfNeededForTabBar:(UITabBar *)tabBar {
    UITabBarItem *selected = tabBar.selectedItem;
    NSArray<UITabBarItem *> *items = tabBar.items;
    if (!selected || items.count == 0) return;

    UITabBarItem *last = objc_getAssociatedObject(tabBar, ChromeLastSelectedItemKey);
    if (last == selected) return;
    objc_setAssociatedObject(tabBar, ChromeLastSelectedItemKey, selected, OBJC_ASSOCIATION_RETAIN_NONATOMIC);

    NSUInteger index = [items indexOfObjectIdenticalTo:selected];
    if (index == NSNotFound) return;

    NSMutableArray<UIImageView *> *icons = [NSMutableArray array];
    [self collectImageViewsInView:tabBar into:icons];
    if (icons.count == 0) return;

    CGFloat targetX = CGRectGetWidth(tabBar.bounds) * (((CGFloat)index + 0.5) / (CGFloat)items.count);
    UIImageView *target = nil;
    CGFloat bestDistance = CGFLOAT_MAX;
    for (UIImageView *icon in icons) {
        CGPoint center = [icon.superview convertPoint:icon.center toView:tabBar];
        if (center.y < 0.0 || center.y > CGRectGetHeight(tabBar.bounds)) continue;
        CGFloat distance = fabs(center.x - targetX);
        if (distance < bestDistance) {
            bestDistance = distance;
            target = icon;
        }
    }
    if (!target || bestDistance > CGRectGetWidth(tabBar.bounds) / MAX(2.0, (CGFloat)items.count)) return;

    [target.layer removeAllAnimations];
    target.layer.shadowColor = [self neonCyanForTraits:tabBar.traitCollection].CGColor;
    target.layer.shadowRadius = 7.0;
    target.layer.shadowOpacity = UIAccessibilityIsReduceTransparencyEnabled() ? 0.0 : 0.72;
    target.layer.shadowOffset = CGSizeZero;

    if (UIAccessibilityIsReduceMotionEnabled()) {
        target.transform = CGAffineTransformIdentity;
        return;
    }

    target.transform = CGAffineTransformMakeScale(0.78, 0.78);
    [UIView animateWithDuration:0.34
                          delay:0.0
         usingSpringWithDamping:0.48
          initialSpringVelocity:0.75
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                     animations:^{
        target.transform = CGAffineTransformIdentity;
    } completion:^(BOOL finished) {
        target.layer.shadowOpacity = 0.0;
    }];
}

@end
