#import "ChromeGlassButton.h"

@interface ChromeGlassButton ()
@property (nonatomic, strong, readwrite) UILabel *titleLabel;
@property (nonatomic, strong, readwrite) ChromeGlassView *glassView;
@property (nonatomic, strong) NSLayoutConstraint *titleLeading;
@property (nonatomic, strong) NSLayoutConstraint *titleTrailing;
@property (nonatomic, strong) NSLayoutConstraint *titleTop;
@property (nonatomic, strong) NSLayoutConstraint *titleBottom;
@property (nonatomic) BOOL trackingPress;
@end

@implementation ChromeGlassButton

- (instancetype)initWithTitle:(NSString *)title cornerRadius:(CGFloat)cornerRadius {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    _title = [title copy];
    _cornerRadius = MAX(0.0, cornerRadius);
    _contentInsets = UIEdgeInsetsMake(11.0, 18.0, 11.0, 18.0);

    self.isAccessibilityElement = YES;
    self.accessibilityTraits = UIAccessibilityTraitButton;
    self.accessibilityLabel = _title;

    _glassView = [[ChromeGlassView alloc] initWithCornerRadius:_cornerRadius];
    _glassView.translatesAutoresizingMaskIntoConstraints = NO;
    _glassView.userInteractionEnabled = NO;
    [self addSubview:_glassView];

    _titleLabel = [UILabel new];
    _titleLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _titleLabel.text = _title;
    _titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    _titleLabel.adjustsFontForContentSizeCategory = YES;
    _titleLabel.textAlignment = NSTextAlignmentCenter;
    _titleLabel.numberOfLines = 1;
    _titleLabel.textColor = UIColor.labelColor;
    _titleLabel.userInteractionEnabled = NO;
    [_glassView.contentView addSubview:_titleLabel];

    _titleLeading = [_titleLabel.leadingAnchor constraintEqualToAnchor:_glassView.contentView.leadingAnchor constant:_contentInsets.left];
    _titleTrailing = [_titleLabel.trailingAnchor constraintEqualToAnchor:_glassView.contentView.trailingAnchor constant:-_contentInsets.right];
    _titleTop = [_titleLabel.topAnchor constraintEqualToAnchor:_glassView.contentView.topAnchor constant:_contentInsets.top];
    _titleBottom = [_titleLabel.bottomAnchor constraintEqualToAnchor:_glassView.contentView.bottomAnchor constant:-_contentInsets.bottom];
    [NSLayoutConstraint activateConstraints:@[
        [_glassView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_glassView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_glassView.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_glassView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor],
        _titleLeading, _titleTrailing, _titleTop, _titleBottom
    ]];

    [self updateVisualStateAnimated:NO];
    return self;
}

- (void)setTitle:(NSString *)title {
    _title = [title copy];
    self.titleLabel.text = _title;
    self.accessibilityLabel = _title;
    [self invalidateIntrinsicContentSize];
}

- (void)setContentInsets:(UIEdgeInsets)contentInsets {
    _contentInsets = contentInsets;
    self.titleLeading.constant = contentInsets.left;
    self.titleTrailing.constant = -contentInsets.right;
    self.titleTop.constant = contentInsets.top;
    self.titleBottom.constant = -contentInsets.bottom;
    [self invalidateIntrinsicContentSize];
}

- (void)setCornerRadius:(CGFloat)cornerRadius {
    _cornerRadius = MAX(0.0, cornerRadius);
    self.glassView.cornerRadius = _cornerRadius;
}

- (void)setProminent:(BOOL)prominent {
    _prominent = prominent;
    self.glassView.prominent = prominent;
    [self updateVisualStateAnimated:NO];
}

- (void)setEnabled:(BOOL)enabled {
    [super setEnabled:enabled];
    if (!enabled) self.trackingPress = NO;
    [self updateVisualStateAnimated:YES];
}

- (CGSize)intrinsicContentSize {
    CGSize labelSize = [self.titleLabel intrinsicContentSize];
    return CGSizeMake(ceil(labelSize.width + self.contentInsets.left + self.contentInsets.right),
                      ceil(labelSize.height + self.contentInsets.top + self.contentInsets.bottom));
}

- (BOOL)beginTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    if (!self.enabled) return NO;
    self.trackingPress = YES;
    [self updateVisualStateAnimated:YES];
    return YES;
}

- (BOOL)continueTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    BOOL inside = [self pointInside:[touch locationInView:self] withEvent:event];
    if (self.trackingPress != inside) {
        self.trackingPress = inside;
        [self updateVisualStateAnimated:YES];
    }
    return self.enabled;
}

- (void)endTrackingWithTouch:(UITouch *)touch withEvent:(UIEvent *)event {
    BOOL shouldSend = self.trackingPress && [self pointInside:[touch locationInView:self] withEvent:event];
    self.trackingPress = NO;
    [self updateVisualStateAnimated:YES];
    if (shouldSend) [self sendActionsForControlEvents:UIControlEventTouchUpInside];
}

- (void)cancelTrackingWithEvent:(UIEvent *)event {
    self.trackingPress = NO;
    [self updateVisualStateAnimated:YES];
    [super cancelTrackingWithEvent:event];
}

- (void)updateVisualStateAnimated:(BOOL)animated {
    BOOL pressed = self.trackingPress && self.enabled;
    self.titleLabel.alpha = self.enabled ? 1.0 : 0.42;
    self.glassView.alpha = self.enabled ? 1.0 : 0.58;

    void (^changes)(void) = ^{
        self.transform = pressed ? CGAffineTransformMakeScale(0.975, 0.975) : CGAffineTransformIdentity;
        self.glassView.prominent = self.prominent || pressed;
    };

    if (animated && !UIAccessibilityIsReduceMotionEnabled()) {
        [UIView animateWithDuration:0.16 delay:0 options:UIViewAnimationOptionBeginFromCurrentState | UIViewAnimationOptionAllowUserInteraction animations:changes completion:nil];
    } else {
        changes();
    }
}

@end
