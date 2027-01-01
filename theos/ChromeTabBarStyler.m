#import "ChromeTabBarStyler.h"
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#import <math.h>

static const void *ChromeSnowControllerKey = &ChromeSnowControllerKey;
static const void *ChromeLastSelectedItemKey = &ChromeLastSelectedItemKey;
static const void *ChromeSelectionLayerKey = &ChromeSelectionLayerKey;
static const void *ChromeShadowLayerKey = &ChromeShadowLayerKey;

static UIImage *ChromeCreateSnowflakeImage(void) {
    static UIImage *image;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        CGSize size = CGSizeMake(28.0, 28.0);
        UIGraphicsBeginImageContextWithOptions(size, NO, 0.0);
        CGContextRef context = UIGraphicsGetCurrentContext();
        if (context) {
            CGContextSetStrokeColorWithColor(context, [UIColor colorWithWhite:1.0 alpha:0.96].CGColor);
            CGContextSetLineWidth(context, 1.35);
            CGContextSetLineCap(context, kCGLineCapRound);
            CGContextSetLineJoin(context, kCGLineJoinRound);

            CGPoint center = CGPointMake(14.0, 14.0);
            CGFloat outer = 10.8;
            CGFloat branchStart = 6.1;
            CGFloat branchLength = 3.2;
            for (NSInteger arm = 0; arm < 6; arm++) {
                CGFloat angle = (CGFloat)arm * (CGFloat)M_PI / 3.0;
                CGFloat dx = cos(angle);
                CGFloat dy = sin(angle);
                CGPoint tip = CGPointMake(center.x + dx * outer, center.y + dy * outer);
                CGContextMoveToPoint(context, center.x, center.y);
                CGContextAddLineToPoint(context, tip.x, tip.y);

                for (NSInteger side = -1; side <= 1; side += 2) {
                    CGFloat branchAngle = angle + (CGFloat)side * (CGFloat)M_PI / 3.8;
                    CGPoint branchOrigin = CGPointMake(center.x + dx * branchStart,
                                                       center.y + dy * branchStart);
                    CGPoint branchTip = CGPointMake(branchOrigin.x + cos(branchAngle) * branchLength,
                                                    branchOrigin.y + sin(branchAngle) * branchLength);
                    CGContextMoveToPoint(context, branchOrigin.x, branchOrigin.y);
                    CGContextAddLineToPoint(context, branchTip.x, branchTip.y);
                }
            }
            CGContextStrokePath(context);
        }
        image = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    });
    return image;
}

static UIImage *ChromeCreateSnowDustImage(void) {
    static UIImage *image;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        CGSize size = CGSizeMake(8.0, 8.0);
        UIGraphicsBeginImageContextWithOptions(size, NO, 0.0);
        CGContextRef context = UIGraphicsGetCurrentContext();
        if (context) {
            CGContextSetFillColorWithColor(context, [UIColor colorWithWhite:1.0 alpha:0.92].CGColor);
            CGContextFillEllipseInRect(context, CGRectMake(2.0, 2.0, 4.0, 4.0));
        }
        image = UIGraphicsGetImageFromCurrentImageContext();
        UIGraphicsEndImageContext();
    });
    return image;
}

static NSArray<CAEmitterCell *> *ChromeBuildSnowCells(void) {
    static NSArray<CAEmitterCell *> *cells;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        CAEmitterCell *crystal = [CAEmitterCell emitterCell];
        crystal.contents = (id)ChromeCreateSnowflakeImage().CGImage;
        crystal.birthRate = 1.05;
        crystal.lifetime = 4.8;
        crystal.lifetimeRange = 1.0;
        crystal.velocity = 13.0;
        crystal.velocityRange = 8.0;
        crystal.yAcceleration = 3.2;
        crystal.emissionLongitude = (CGFloat)M_PI_2;
        crystal.emissionRange = 0.30;
        crystal.scale = 0.34;
        crystal.scaleRange = 0.20;
        crystal.spinRange = 0.42;
        crystal.alphaRange = 0.18;
        crystal.alphaSpeed = -0.08;

        CAEmitterCell *powder = [CAEmitterCell emitterCell];
        powder.contents = (id)ChromeCreateSnowDustImage().CGImage;
        powder.birthRate = 3.2;
        powder.lifetime = 4.0;
        powder.lifetimeRange = 1.0;
        powder.velocity = 17.0;
        powder.velocityRange = 9.0;
        powder.yAcceleration = 4.2;
        powder.emissionLongitude = (CGFloat)M_PI_2;
        powder.emissionRange = 0.42;
        powder.scale = 0.55;
        powder.scaleRange = 0.42;
        powder.alphaRange = 0.24;
        powder.alphaSpeed = -0.10;

        CAEmitterCell *iceGlint = [CAEmitterCell emitterCell];
        iceGlint.contents = (id)ChromeCreateSnowflakeImage().CGImage;
        iceGlint.birthRate = 0.22;
        iceGlint.lifetime = 2.6;
        iceGlint.lifetimeRange = 0.7;
        iceGlint.velocity = 7.0;
        iceGlint.velocityRange = 4.0;
        iceGlint.yAcceleration = 1.8;
        iceGlint.emissionLongitude = (CGFloat)M_PI_2;
        iceGlint.emissionRange = 0.55;
        iceGlint.scale = 0.19;
        iceGlint.scaleRange = 0.10;
        iceGlint.spinRange = 0.7;
        iceGlint.alphaRange = 0.15;
        iceGlint.alphaSpeed = -0.24;

        cells = @[crystal, powder, iceGlint];
    });
    return cells;
}

@interface ChromeSnowEffectController : NSObject
@property (nonatomic, weak) UITabBar *tabBar;
@property (nonatomic, strong) CAEmitterLayer *snowLayer;
@property (nonatomic, strong) CAShapeLayer *snowCapLayer;
@property (nonatomic, strong) CAShapeLayer *selectionLayer;
@property (nonatomic, strong) CALayer *shadowLayer;
@property (nonatomic) NSInteger lastSelectedIndex;
- (instancetype)initWithTabBar:(UITabBar *)tabBar;
- (void)layout;
- (void)updateEnvironment;
@end

@implementation ChromeSnowEffectController

- (instancetype)initWithTabBar:(UITabBar *)tabBar {
    self = [super init];
    if (!self) return nil;

    _tabBar = tabBar;
    _lastSelectedIndex = NSNotFound;

    _selectionLayer = [CAShapeLayer layer];
    _selectionLayer.name = @"Chrome.Winter.SelectedTabCapsule";
    _selectionLayer.fillColor = [UIColor colorWithWhite:1.0 alpha:0.13].CGColor;
    _selectionLayer.strokeColor = [UIColor colorWithWhite:1.0 alpha:0.10].CGColor;
    _selectionLayer.lineWidth = 0.7;
    [tabBar.layer insertSublayer:_selectionLayer atIndex:0];

    _shadowLayer = [CALayer layer];
    _shadowLayer.name = @"Chrome.Winter.FloatingPillShadow";

    _snowCapLayer = [CAShapeLayer layer];
    _snowCapLayer.name = @"Chrome.Winter.SnowCap";
    _snowCapLayer.fillColor = [UIColor colorWithWhite:1.0 alpha:0.58].CGColor;
    _snowCapLayer.strokeColor = UIColor.clearColor.CGColor;
    _snowCapLayer.shadowColor = UIColor.whiteColor.CGColor;
    _snowCapLayer.shadowOffset = CGSizeMake(0.0, 1.0);
    _snowCapLayer.shadowRadius = 3.0;
    _snowCapLayer.shadowOpacity = 0.42;
    [tabBar.layer addSublayer:_snowCapLayer];

    _snowLayer = [CAEmitterLayer layer];
    _snowLayer.name = @"Chrome.Winter.Snowfall";
    _snowLayer.emitterShape = kCAEmitterLayerLine;
    _snowLayer.emitterMode = kCAEmitterLayerSurface;
    _snowLayer.renderMode = kCAEmitterLayerUnordered;
    _snowLayer.emitterCells = ChromeBuildSnowCells();
    _snowLayer.masksToBounds = YES;
    _snowLayer.zPosition = 2.0;
    [tabBar.layer addSublayer:_snowLayer];

    NSNotificationCenter *center = NSNotificationCenter.defaultCenter;
    [center addObserver:self selector:@selector(updateEnvironment) name:UIApplicationDidBecomeActiveNotification object:nil];
    [center addObserver:self selector:@selector(updateEnvironment) name:UIApplicationWillResignActiveNotification object:nil];
    [center addObserver:self selector:@selector(updateEnvironment) name:UIAccessibilityReduceMotionStatusDidChangeNotification object:nil];
    [center addObserver:self selector:@selector(updateEnvironment) name:NSProcessInfoPowerStateDidChangeNotification object:nil];

    [self layout];
    [self updateEnvironment];
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)layout {
    UITabBar *tabBar = self.tabBar;
    if (!tabBar) return;

    CGRect bounds = tabBar.bounds;

    CALayer *hostLayer = tabBar.layer.superlayer;
    if (hostLayer && self.shadowLayer.superlayer != hostLayer) {
        [self.shadowLayer removeFromSuperlayer];
        [hostLayer insertSublayer:self.shadowLayer below:tabBar.layer];
    }
    self.shadowLayer.frame = tabBar.frame;
    self.shadowLayer.cornerRadius = CGRectGetHeight(bounds) * 0.5;
    self.shadowLayer.shadowColor = [UIColor colorWithRed:0.0 green:0.02 blue:0.08 alpha:1.0].CGColor;
    self.shadowLayer.shadowOpacity = 0.38;
    self.shadowLayer.shadowRadius = 18.0;
    self.shadowLayer.shadowOffset = CGSizeMake(0.0, 8.0);
    self.shadowLayer.shadowPath = [UIBezierPath bezierPathWithRoundedRect:self.shadowLayer.bounds cornerRadius:self.shadowLayer.cornerRadius].CGPath;

    NSUInteger itemCount = tabBar.items.count;
    NSUInteger selectedIndex = tabBar.selectedItem ? [tabBar.items indexOfObjectIdenticalTo:tabBar.selectedItem] : NSNotFound;
    if (itemCount > 0 && selectedIndex != NSNotFound) {
        CGFloat slotWidth = CGRectGetWidth(bounds) / (CGFloat)itemCount;
        CGFloat capsuleWidth = MAX(42.0, slotWidth - 10.0);
        CGFloat capsuleHeight = 48.0;
        CGRect capsuleFrame = CGRectMake(
            slotWidth * (CGFloat)selectedIndex + (slotWidth - capsuleWidth) * 0.5,
            (CGRectGetHeight(bounds) - capsuleHeight) * 0.5,
            capsuleWidth,
            capsuleHeight
        );
        BOOL sizeChanged = fabs(CGRectGetWidth(self.selectionLayer.bounds) - capsuleWidth) > 0.5 ||
                           fabs(CGRectGetHeight(self.selectionLayer.bounds) - capsuleHeight) > 0.5;
        if (!self.selectionLayer.path || sizeChanged) {
            self.selectionLayer.bounds = CGRectMake(0.0, 0.0, capsuleWidth, capsuleHeight);
            self.selectionLayer.position = CGPointMake(CGRectGetMidX(capsuleFrame), CGRectGetMidY(capsuleFrame));
            self.selectionLayer.path = [UIBezierPath bezierPathWithRoundedRect:self.selectionLayer.bounds cornerRadius:capsuleHeight * 0.5].CGPath;
        } else {
            CGPoint targetPosition = CGPointMake(CGRectGetMidX(capsuleFrame), CGRectGetMidY(capsuleFrame));
            BOOL selectionChanged = self.lastSelectedIndex != (NSInteger)selectedIndex;
            if (selectionChanged && self.lastSelectedIndex != NSNotFound && !UIAccessibilityIsReduceMotionEnabled()) {
                CGPoint currentPosition = self.selectionLayer.presentationLayer
                    ? ((CALayer *)self.selectionLayer.presentationLayer).position
                    : self.selectionLayer.position;
                CASpringAnimation *slide = [CASpringAnimation animationWithKeyPath:@"position"];
                slide.fromValue = [NSValue valueWithCGPoint:currentPosition];
                slide.toValue = [NSValue valueWithCGPoint:targetPosition];
                slide.damping = 22.0;
                slide.stiffness = 260.0;
                slide.mass = 0.85;
                slide.duration = MIN(0.42, slide.settlingDuration);
                [self.selectionLayer addAnimation:slide forKey:@"Chrome.Winter.SelectionSlide"];
            }
            self.selectionLayer.position = targetPosition;
        }
        self.lastSelectedIndex = (NSInteger)selectedIndex;
    }

    self.snowCapLayer.frame = bounds;
    self.snowLayer.frame = bounds;
    self.snowLayer.emitterPosition = CGPointMake(CGRectGetMidX(bounds), -1.0);
    self.snowLayer.emitterSize = CGSizeMake(CGRectGetWidth(bounds), 1.0);

    CGFloat width = CGRectGetWidth(bounds);
    UIBezierPath *snowCap = [UIBezierPath bezierPath];
    [snowCap moveToPoint:CGPointMake(0.0, 0.0)];
    [snowCap addLineToPoint:CGPointMake(width, 0.0)];
    [snowCap addLineToPoint:CGPointMake(width, 4.0)];
    [snowCap addCurveToPoint:CGPointMake(width * 0.76, 3.0)
               controlPoint1:CGPointMake(width * 0.94, 5.6)
               controlPoint2:CGPointMake(width * 0.85, 1.1)];
    [snowCap addCurveToPoint:CGPointMake(width * 0.48, 4.2)
               controlPoint1:CGPointMake(width * 0.65, 4.5)
               controlPoint2:CGPointMake(width * 0.57, 2.1)];
    [snowCap addCurveToPoint:CGPointMake(width * 0.19, 3.1)
               controlPoint1:CGPointMake(width * 0.37, 6.0)
               controlPoint2:CGPointMake(width * 0.28, 1.4)];
    [snowCap addCurveToPoint:CGPointMake(0.0, 4.5)
               controlPoint1:CGPointMake(width * 0.10, 5.7)
               controlPoint2:CGPointMake(width * 0.04, 3.4)];
    [snowCap closePath];
    self.snowCapLayer.path = snowCap.CGPath;
    self.snowCapLayer.shadowPath = snowCap.CGPath;
}

- (void)updateEnvironment {
    if (!NSThread.isMainThread) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self updateEnvironment];
        });
        return;
    }
    UITabBar *tabBar = self.tabBar;
    BOOL shouldAnimate = tabBar.window != nil &&
        UIApplication.sharedApplication.applicationState == UIApplicationStateActive &&
        !UIAccessibilityIsReduceMotionEnabled() &&
        !NSProcessInfo.processInfo.isLowPowerModeEnabled;
    self.snowLayer.birthRate = shouldAnimate ? 1.0 : 0.0;
}

@end

@interface ChromeTabBarStyler ()
+ (void)animateSelectionIfNeededForTabBar:(UITabBar *)tabBar;
@end

@implementation ChromeTabBarStyler

+ (UIColor *)winterAccentForTraits:(UITraitCollection *)traits {
    if (traits.userInterfaceStyle == UIUserInterfaceStyleDark) {
        return [UIColor colorWithRed:0.76 green:0.91 blue:1.0 alpha:1.0];
    }
    return [UIColor colorWithRed:0.22 green:0.48 blue:0.68 alpha:1.0];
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
                ? [UIColor colorWithWhite:0.055 alpha:0.86]
                : [UIColor colorWithWhite:0.96 alpha:0.88];
        }];
        appearance.shadowColor = UIColor.clearColor;
    });

    UIColor *active = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        return [self winterAccentForTraits:traits];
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
    tabBar.backgroundColor = UIColor.clearColor;
    tabBar.layer.cornerRadius = CGRectGetHeight(tabBar.bounds) * 0.5;
    tabBar.layer.cornerCurve = kCACornerCurveContinuous;
    tabBar.layer.masksToBounds = YES;
    tabBar.clipsToBounds = YES;

    ChromeSnowEffectController *controller = objc_getAssociatedObject(tabBar, ChromeSnowControllerKey);
    if (!controller) {
        controller = [[ChromeSnowEffectController alloc] initWithTabBar:tabBar];
        objc_setAssociatedObject(tabBar, ChromeSnowControllerKey, controller, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    [controller layout];
    [controller updateEnvironment];
    [self animateSelectionIfNeededForTabBar:tabBar];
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

    ChromeSnowEffectController *controller = objc_getAssociatedObject(tabBar, ChromeSnowControllerKey);
    CAShapeLayer *capsule = controller.selectionLayer;
    if (capsule) {
        CGFloat slotWidth = CGRectGetWidth(tabBar.bounds) / (CGFloat)items.count;
        CGFloat capsuleWidth = MAX(42.0, slotWidth - 10.0);
        CGFloat capsuleHeight = 48.0;
        CGRect targetFrame = CGRectMake(
            slotWidth * (CGFloat)index + (slotWidth - capsuleWidth) * 0.5,
            (CGRectGetHeight(tabBar.bounds) - capsuleHeight) * 0.5,
            capsuleWidth,
            capsuleHeight
        );
        CGRect oldFrame = capsule.frame;
        capsule.frame = targetFrame;
        capsule.path = [UIBezierPath bezierPathWithRoundedRect:capsule.bounds cornerRadius:capsuleHeight * 0.5].CGPath;
        if (!UIAccessibilityIsReduceMotionEnabled() && !CGRectIsEmpty(oldFrame)) {
            CASpringAnimation *slide = [CASpringAnimation animationWithKeyPath:@"position"];
            slide.fromValue = [NSValue valueWithCGPoint:CGPointMake(CGRectGetMidX(oldFrame), CGRectGetMidY(oldFrame))];
            slide.toValue = [NSValue valueWithCGPoint:CGPointMake(CGRectGetMidX(targetFrame), CGRectGetMidY(targetFrame))];
            slide.damping = 22.0;
            slide.stiffness = 190.0;
            slide.mass = 1.0;
            slide.initialVelocity = 0.0;
            slide.duration = slide.settlingDuration;
            [capsule addAnimation:slide forKey:@"Chrome.Winter.CapsuleSlide"];
        }
    }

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

    [target.layer removeAnimationForKey:@"Chrome.Winter.Selection"];
    if (UIAccessibilityIsReduceMotionEnabled()) {
        target.transform = CGAffineTransformIdentity;
        return;
    }

    target.transform = CGAffineTransformMakeScale(0.84, 0.84);
    [UIView animateWithDuration:0.32
                          delay:0.0
         usingSpringWithDamping:0.56
          initialSpringVelocity:0.65
                        options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction
                     animations:^{
        target.transform = CGAffineTransformIdentity;
    } completion:nil];
}

@end
