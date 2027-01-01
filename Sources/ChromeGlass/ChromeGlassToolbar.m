#import "ChromeGlassToolbar.h"

@interface ChromeGlassToolbar ()
@property (nonatomic, strong, readwrite) UILabel *titleLabel;
@property (nonatomic, strong, readwrite) UILabel *subtitleLabel;
@property (nonatomic, strong, readwrite) UIStackView *leadingItems;
@property (nonatomic, strong, readwrite) UIStackView *trailingItems;
@property (nonatomic, strong) UIStackView *titleStack;
@property (nonatomic, strong) UIStackView *rootStack;
@property (nonatomic, strong) NSLayoutConstraint *leadingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *trailingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *topConstraint;
@property (nonatomic, strong) NSLayoutConstraint *bottomConstraint;
@end

@implementation ChromeGlassToolbar

- (instancetype)initWithTitle:(NSString *)title subtitle:(NSString *)subtitle cornerRadius:(CGFloat)cornerRadius {
    self = [super initWithCornerRadius:cornerRadius];
    if (!self) return nil;

    _title = [title copy];
    _subtitle = [subtitle copy];
    _contentInsets = UIEdgeInsetsMake(10.0, 14.0, 10.0, 14.0);
    _itemSpacing = 10.0;

    _leadingItems = [self newHorizontalStack];
    _trailingItems = [self newHorizontalStack];

    _titleLabel = [UILabel new];
    _titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    _titleLabel.adjustsFontForContentSizeCategory = YES;
    _titleLabel.textColor = UIColor.labelColor;
    _titleLabel.numberOfLines = 1;
    _titleLabel.text = _title;

    _subtitleLabel = [UILabel new];
    _subtitleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
    _subtitleLabel.adjustsFontForContentSizeCategory = YES;
    _subtitleLabel.textColor = UIColor.secondaryLabelColor;
    _subtitleLabel.numberOfLines = 1;
    _subtitleLabel.text = _subtitle;

    _titleStack = [[UIStackView alloc] initWithArrangedSubviews:@[_titleLabel, _subtitleLabel]];
    _titleStack.axis = UILayoutConstraintAxisVertical;
    _titleStack.alignment = UIStackViewAlignmentCenter;
    _titleStack.spacing = 1.0;

    _rootStack = [[UIStackView alloc] initWithArrangedSubviews:@[_leadingItems, _titleStack, _trailingItems]];
    _rootStack.translatesAutoresizingMaskIntoConstraints = NO;
    _rootStack.axis = UILayoutConstraintAxisHorizontal;
    _rootStack.alignment = UIStackViewAlignmentCenter;
    _rootStack.distribution = UIStackViewDistributionFill;
    _rootStack.spacing = _itemSpacing;
    [self.contentView addSubview:_rootStack];

    _leadingConstraint = [_rootStack.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:_contentInsets.left];
    _trailingConstraint = [_rootStack.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-_contentInsets.right];
    _topConstraint = [_rootStack.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:_contentInsets.top];
    _bottomConstraint = [_rootStack.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-_contentInsets.bottom];
    [NSLayoutConstraint activateConstraints:@[_leadingConstraint, _trailingConstraint, _topConstraint, _bottomConstraint]];

    [_titleStack setContentHuggingPriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    [_titleStack setContentCompressionResistancePriority:UILayoutPriorityDefaultLow forAxis:UILayoutConstraintAxisHorizontal];
    [self updateTitleVisibility];
    return self;
}

- (UIStackView *)newHorizontalStack {
    UIStackView *stack = [UIStackView new];
    stack.axis = UILayoutConstraintAxisHorizontal;
    stack.alignment = UIStackViewAlignmentCenter;
    stack.spacing = 6.0;
    stack.translatesAutoresizingMaskIntoConstraints = NO;
    return stack;
}

- (void)setTitle:(NSString *)title {
    _title = [title copy];
    self.titleLabel.text = _title;
    [self updateTitleVisibility];
}

- (void)setSubtitle:(NSString *)subtitle {
    _subtitle = [subtitle copy];
    self.subtitleLabel.text = _subtitle;
    [self updateTitleVisibility];
}

- (void)setContentInsets:(UIEdgeInsets)contentInsets {
    _contentInsets = contentInsets;
    self.leadingConstraint.constant = contentInsets.left;
    self.trailingConstraint.constant = -contentInsets.right;
    self.topConstraint.constant = contentInsets.top;
    self.bottomConstraint.constant = -contentInsets.bottom;
}

- (void)setItemSpacing:(CGFloat)itemSpacing {
    _itemSpacing = MAX(0.0, itemSpacing);
    self.rootStack.spacing = _itemSpacing;
}

- (void)addLeadingItem:(UIView *)view {
    if (view.superview) [view removeFromSuperview];
    [self.leadingItems addArrangedSubview:view];
}

- (void)addTrailingItem:(UIView *)view {
    if (view.superview) [view removeFromSuperview];
    [self.trailingItems addArrangedSubview:view];
}

- (void)updateTitleVisibility {
    BOOL visible = self.title.length > 0 || self.subtitle.length > 0;
    self.titleStack.hidden = !visible;
    self.titleLabel.hidden = self.title.length == 0;
    self.subtitleLabel.hidden = self.subtitle.length == 0;
}

@end
