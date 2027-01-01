#import "ChromeTabGlyphView.h"
#import <QuartzCore/QuartzCore.h>

@interface ChromeTabGlyphView ()
@property (nonatomic) ChromeTabGlyphKind kind;
@property (nonatomic) BOOL selected;
@property (nonatomic, strong) NSMutableArray<CAShapeLayer *> *strokes;
@property (nonatomic, strong) NSMutableArray<CAShapeLayer *> *fills;
@end

@implementation ChromeTabGlyphView

- (instancetype)initWithKind:(ChromeTabGlyphKind)kind {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;
    _kind = kind;
    _strokes = [NSMutableArray array];
    _fills = [NSMutableArray array];
    self.backgroundColor = UIColor.clearColor;
    self.userInteractionEnabled = NO;
    self.isAccessibilityElement = NO;
    [self buildGlyph];
    [self setSelected:NO animated:NO];
    return self;
}

- (CAShapeLayer *)strokeLayerWithPath:(UIBezierPath *)path {
    CAShapeLayer *layer = [CAShapeLayer layer];
    layer.path = path.CGPath;
    layer.fillColor = UIColor.clearColor.CGColor;
    layer.strokeColor = UIColor.whiteColor.CGColor;
    layer.lineWidth = 1.65;
    layer.lineCap = kCALineCapRound;
    layer.lineJoin = kCALineJoinRound;
    layer.strokeEnd = 1.0;
    [self.layer addSublayer:layer];
    [self.strokes addObject:layer];
    return layer;
}

- (CAShapeLayer *)fillLayerWithPath:(UIBezierPath *)path {
    CAShapeLayer *layer = [CAShapeLayer layer];
    layer.path = path.CGPath;
    layer.fillColor = UIColor.whiteColor.CGColor;
    layer.strokeColor = UIColor.clearColor.CGColor;
    [self.layer addSublayer:layer];
    [self.fills addObject:layer];
    return layer;
}

- (void)buildGlyph {
    // All geometry is authored as vector paths on a 28 x 28 design grid.
    // No SF Symbols, emoji, or bitmap assets are used.
    switch (self.kind) {
        case ChromeTabGlyphKindHome: {
            UIBezierPath *roof = [UIBezierPath bezierPath];
            [roof moveToPoint:CGPointMake(3.5, 13.0)];
            [roof addLineToPoint:CGPointMake(14.0, 4.2)];
            [roof addLineToPoint:CGPointMake(24.5, 13.0)];
            [self strokeLayerWithPath:roof];

            UIBezierPath *body = [UIBezierPath bezierPath];
            [body moveToPoint:CGPointMake(6.2, 11.8)];
            [body addLineToPoint:CGPointMake(6.2, 23.0)];
            [body addQuadCurveToPoint:CGPointMake(7.4, 24.2) controlPoint:CGPointMake(6.2, 24.2)];
            [body addLineToPoint:CGPointMake(20.6, 24.2)];
            [body addQuadCurveToPoint:CGPointMake(21.8, 23.0) controlPoint:CGPointMake(21.8, 24.2)];
            [body addLineToPoint:CGPointMake(21.8, 11.8)];
            [self strokeLayerWithPath:body];

            UIBezierPath *door = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(11.2, 16.0, 5.6, 8.2) cornerRadius:2.2];
            [self strokeLayerWithPath:door];
            break;
        }
        case ChromeTabGlyphKindSearch: {
            UIBezierPath *lens = [UIBezierPath bezierPathWithOvalInRect:CGRectMake(3.4, 3.2, 15.5, 15.5)];
            [self strokeLayerWithPath:lens];
            UIBezierPath *handle = [UIBezierPath bezierPath];
            [handle moveToPoint:CGPointMake(15.0, 15.0)];
            [handle addCurveToPoint:CGPointMake(24.5, 24.2)
                      controlPoint1:CGPointMake(18.2, 18.2)
                      controlPoint2:CGPointMake(21.0, 22.5)];
            [self strokeLayerWithPath:handle];
            break;
        }
        case ChromeTabGlyphKindLibrary: {
            UIBezierPath *left = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(3.1, 5.2, 6.2, 18.0) cornerRadius:1.7];
            [self strokeLayerWithPath:left];
            UIBezierPath *middle = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(10.9, 3.5, 6.2, 19.7) cornerRadius:1.7];
            [self strokeLayerWithPath:middle];
            UIBezierPath *right = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(18.7, 5.2, 6.2, 18.0) cornerRadius:1.7];
            [self strokeLayerWithPath:right];

            UIBezierPath *spines = [UIBezierPath bezierPath];
            [spines moveToPoint:CGPointMake(5.3, 9.0)]; [spines addLineToPoint:CGPointMake(7.1, 9.0)];
            [spines moveToPoint:CGPointMake(13.0, 8.0)]; [spines addLineToPoint:CGPointMake(15.0, 8.0)];
            [spines moveToPoint:CGPointMake(20.8, 9.0)]; [spines addLineToPoint:CGPointMake(22.8, 9.0)];
            [self strokeLayerWithPath:spines];
            break;
        }
        case ChromeTabGlyphKindCreate: {
            UIBezierPath *sheet = [UIBezierPath bezierPathWithRoundedRect:CGRectMake(4.0, 3.2, 15.2, 20.8) cornerRadius:3.0];
            [self strokeLayerWithPath:sheet];

            UIBezierPath *pen = [UIBezierPath bezierPath];
            [pen moveToPoint:CGPointMake(14.8, 18.7)];
            [pen addLineToPoint:CGPointMake(22.5, 11.0)];
            [pen addQuadCurveToPoint:CGPointMake(24.4, 12.9) controlPoint:CGPointMake(24.4, 11.0)];
            [pen addLineToPoint:CGPointMake(16.7, 20.6)];
            [pen addLineToPoint:CGPointMake(13.8, 21.5)];
            [pen closePath];
            [self strokeLayerWithPath:pen];

            UIBezierPath *spark = [UIBezierPath bezierPath];
            [spark moveToPoint:CGPointMake(21.2, 3.0)];
            [spark addLineToPoint:CGPointMake(21.2, 7.8)];
            [spark moveToPoint:CGPointMake(18.8, 5.4)];
            [spark addLineToPoint:CGPointMake(23.6, 5.4)];
            [self strokeLayerWithPath:spark];
            break;
        }
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGFloat scale = MIN(CGRectGetWidth(self.bounds), CGRectGetHeight(self.bounds)) / 28.0;
    CGPoint center = CGPointMake(CGRectGetMidX(self.bounds), CGRectGetMidY(self.bounds));
    for (CAShapeLayer *layer in [self.strokes arrayByAddingObjectsFromArray:self.fills]) {
        layer.bounds = CGRectMake(0.0, 0.0, 28.0, 28.0);
        layer.position = center;
        layer.affineTransform = CGAffineTransformMakeScale(scale, scale);
        layer.contentsScale = UIScreen.mainScreen.scale;
    }
}

- (void)traitCollectionDidChange:(UITraitCollection *)previousTraitCollection {
    [super traitCollectionDidChange:previousTraitCollection];
    if (!previousTraitCollection ||
        [self.traitCollection hasDifferentColorAppearanceComparedToTraitCollection:previousTraitCollection]) {
        [self setSelected:self.selected animated:NO];
    }
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    _selected = selected;
    UIColor *color = selected
        ? [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
            return traits.userInterfaceStyle == UIUserInterfaceStyleDark
                ? [UIColor colorWithRed:0.70 green:0.88 blue:1.0 alpha:1.0]
                : [UIColor colorWithRed:0.16 green:0.39 blue:0.60 alpha:1.0];
        }]
        : UIColor.secondaryLabelColor;
    for (NSUInteger index = 0; index < self.strokes.count; index++) {
        CAShapeLayer *layer = self.strokes[index];
        layer.strokeColor = color.CGColor;
        layer.lineWidth = selected ? 2.05 : 1.55;
        if (animated && selected && !UIAccessibilityIsReduceMotionEnabled()) {
            CABasicAnimation *draw = [CABasicAnimation animationWithKeyPath:@"strokeEnd"];
            draw.fromValue = @0.68;
            draw.toValue = @1.0;
            draw.duration = 0.24;
            draw.beginTime = CACurrentMediaTime() + (CFTimeInterval)index * 0.018;
            draw.timingFunction = [CAMediaTimingFunction functionWithControlPoints:0.22 :0.72 :0.28 :1.0];
            [layer addAnimation:draw forKey:@"Chrome.TabGlyph.Draw"];
        }
    }
    for (CAShapeLayer *layer in self.fills) layer.fillColor = color.CGColor;

    if (!animated || UIAccessibilityIsReduceMotionEnabled()) {
        self.layer.transform = CATransform3DIdentity;
        self.alpha = selected ? 1.0 : 0.82;
        return;
    }
    CASpringAnimation *spring = [CASpringAnimation animationWithKeyPath:@"transform.scale"];
    spring.fromValue = @(selected ? 0.88 : 1.08);
    spring.toValue = @(selected ? 1.10 : 1.0);
    spring.damping = 15.0;
    spring.stiffness = 230.0;
    spring.mass = 0.65;
    spring.duration = spring.settlingDuration;
    [self.layer addAnimation:spring forKey:@"Chrome.TabGlyph.Spring"];
    self.layer.transform = CATransform3DMakeScale(selected ? 1.10 : 1.0, selected ? 1.10 : 1.0, 1.0);
    self.alpha = selected ? 1.0 : 0.82;
}

@end
