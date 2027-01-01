#import "ChromeGlassView.h"

@interface ChromeGlassView ()
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UIVisualEffectView *materialView;
@property (nonatomic, strong) UIView *opaqueSurface;
@property (nonatomic, strong) UIView *highlightView;
@property (nonatomic, strong) CAGradientLayer *specularLayer;
@end

@implementation ChromeGlassView

- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    _cornerRadius = MAX(0.0, cornerRadius);
    self.backgroundColor = UIColor.clearColor;
    self.clipsToBounds = YES;
    self.layer.cornerCurve = kCACornerCurveContinuous;

    _opaqueSurface = [UIView new];
    _opaqueSurface.translatesAutoresizingMaskIntoConstraints = NO;
    _opaqueSurface.userInteractionEnabled = NO;
    [self addSubview:_opaqueSurface];

    _materialView = [[UIVisualEffectView alloc] initWithEffect:nil];
    _materialView.translatesAutoresizingMaskIntoConstraints = NO;
    _materialView.userInteractionEnabled = NO;
    [self addSubview:_materialView];

    _contentView = _materialView.contentView;

    _highlightView = [UIView new];
    _highlightView.translatesAutoresizingMaskIntoConstraints = NO;
    _highlightView.userInteractionEnabled = NO;
    _highlightView.backgroundColor = UIColor.clearColor;
    _highlightView.layer.borderWidth = 1.0 / UIScreen.mainScreen.scale;
    _highlightView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.20].CGColor;
    [self addSubview:_highlightView];

    // A restrained two-edge reflection gives the material depth without
    // animating or continuously invalidating the view during scrolling.
    _specularLayer = [CAGradientLayer layer];
    _specularLayer.startPoint = CGPointMake(0.5, 0.0);
    _specularLayer.endPoint = CGPointMake(0.5, 1.0);
    _specularLayer.locations = @[@0.0, @0.28, @0.72, @1.0];
    [_highlightView.layer addSublayer:_specularLayer];

    [NSLayoutConstraint activateConstraints:@[
        [_opaqueSurface.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_opaqueSurface.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_opaqueSurface.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_opaqueSurface.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        [_materialView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_materialView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_materialView.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_materialView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        [_highlightView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_highlightView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_highlightView.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_highlightView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
    ]];

    [NSNotificationCenter.defaultCenter addObserver:self
                                               selector:@selector(refreshMaterial)
                                                   name:UIAccessibilityReduceTransparencyStatusDidChangeNotification
                                                 object:nil];
    [self refreshMaterial];
    return self;
}

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)setCornerRadius:(CGFloat)cornerRadius {
    _cornerRadius = MAX(0.0, cornerRadius);
    [self setNeedsLayout];
}

- (void)setProminent:(BOOL)prominent {
    _prominent = prominent;
    [self refreshMaterial];
}

- (void)layoutSubviews {
    [super layoutSubviews];
    self.layer.cornerRadius = self.cornerRadius;
    self.opaqueSurface.layer.cornerRadius = self.cornerRadius;
    self.materialView.layer.cornerRadius = self.cornerRadius;
    self.materialView.clipsToBounds = YES;
    self.highlightView.layer.cornerRadius = self.cornerRadius;
    self.specularLayer.frame = self.highlightView.bounds;
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    if ([self.traitCollection hasDifferentColorAppearanceComparedToTraitCollection:previousTraitCollection]) {
        [self refreshMaterial];
    }
}

- (void)refreshMaterial {
    BOOL reduceTransparency = UIAccessibilityIsReduceTransparencyEnabled();
    if (reduceTransparency) {
        self.materialView.effect = nil;
        self.opaqueSurface.hidden = NO;
        UIColor *surface = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
            return traits.userInterfaceStyle == UIUserInterfaceStyleDark
                ? [UIColor colorWithWhite:0.10 alpha:0.98]
                : [UIColor colorWithWhite:0.96 alpha:0.98];
        }];
        self.opaqueSurface.backgroundColor = surface;
        self.highlightView.layer.borderColor = [UIColor separatorColor].CGColor;
        self.specularLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:0.045].CGColor,
            (id)UIColor.clearColor.CGColor,
            (id)UIColor.clearColor.CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:0.018].CGColor
        ];
    } else {
        self.opaqueSurface.hidden = YES;
        UIBlurEffectStyle style = self.prominent
            ? UIBlurEffectStyleSystemMaterial
            : UIBlurEffectStyleSystemThinMaterial;
        self.materialView.effect = [UIBlurEffect effectWithStyle:style];
        self.highlightView.layer.borderColor = [UIColor colorWithWhite:1.0 alpha:0.20].CGColor;
        CGFloat topAlpha = self.prominent ? 0.20 : 0.13;
        CGFloat bottomAlpha = self.prominent ? 0.055 : 0.035;
        self.specularLayer.colors = @[
            (id)[UIColor colorWithWhite:1.0 alpha:topAlpha].CGColor,
            (id)UIColor.clearColor.CGColor,
            (id)UIColor.clearColor.CGColor,
            (id)[UIColor colorWithWhite:1.0 alpha:bottomAlpha].CGColor
        ];
    }
    self.highlightView.alpha = self.prominent ? 1.0 : 0.72;
}

@end
