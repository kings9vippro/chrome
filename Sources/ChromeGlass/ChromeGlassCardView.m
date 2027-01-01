#import "ChromeGlassCardView.h"

@interface ChromeGlassCardView ()
@property (nonatomic, strong, readwrite) UILabel *titleLabel;
@property (nonatomic, strong, readwrite) UILabel *subtitleLabel;
@property (nonatomic, strong, readwrite) UIView *bodyView;
@property (nonatomic, strong) UIStackView *rootStack;
@property (nonatomic, strong) UIStackView *headerStack;
@property (nonatomic, strong) UIStackView *textStack;
@property (nonatomic, strong) NSLayoutConstraint *leadingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *trailingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *topConstraint;
@property (nonatomic, strong) NSLayoutConstraint *bottomConstraint;
@end

@implementation ChromeGlassCardView

- (instancetype)initWithTitle:(NSString *)title subtitle:(NSString *)subtitle cornerRadius:(CGFloat)cornerRadius {
    self = [super initWithCornerRadius:cornerRadius];
    if (!self) return nil;

    _title = [title copy];
    _subtitle = [subtitle copy];
    _contentInsets = UIEdgeInsetsMake(16.0, 16.0, 16.0, 16.0);
    _headerSpacing = 12.0;

    _titleLabel = [UILabel new];
    _titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleHeadline];
    _titleLabel.adjustsFontForContentSizeCategory = YES;
    _titleLabel.textColor = UIColor.labelColor;
    _titleLabel.numberOfLines = 0;
    _titleLabel.text = _title;

    _subtitleLabel = [UILabel new];
    _subtitleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
    _subtitleLabel.adjustsFontForContentSizeCategory = YES;
    _subtitleLabel.textColor = UIColor.secondaryLabelColor;
    _subtitleLabel.numberOfLines = 0;
    _subtitleLabel.text = _subtitle;

    _textStack = [[UIStackView alloc] initWithArrangedSubviews:@[_titleLabel, _subtitleLabel]];
    _textStack.axis = UILayoutConstraintAxisVertical;
    _textStack.alignment = UIStackViewAlignmentFill;
    _textStack.spacing = 3.0;

    _headerStack = [[UIStackView alloc] initWithArrangedSubviews:@[_textStack]];
    _headerStack.axis = UILayoutConstraintAxisHorizontal;
    _headerStack.alignment = UIStackViewAlignmentCenter;

    _bodyView = [UIView new];
    _bodyView.translatesAutoresizingMaskIntoConstraints = NO;

    _rootStack = [[UIStackView alloc] initWithArrangedSubviews:@[_headerStack, _bodyView]];
    _rootStack.translatesAutoresizingMaskIntoConstraints = NO;
    _rootStack.axis = UILayoutConstraintAxisVertical;
    _rootStack.alignment = UIStackViewAlignmentFill;
    _rootStack.spacing = _headerSpacing;
    [self.contentView addSubview:_rootStack];

    _leadingConstraint = [_rootStack.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:_contentInsets.left];
    _trailingConstraint = [_rootStack.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-_contentInsets.right];
    _topConstraint = [_rootStack.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:_contentInsets.top];
    _bottomConstraint = [_rootStack.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-_contentInsets.bottom];
    [NSLayoutConstraint activateConstraints:@[_leadingConstraint, _trailingConstraint, _topConstraint, _bottomConstraint]];

    [self updateHeaderVisibility];
    return self;
}

- (void)setTitle:(NSString *)title {
    _title = [title copy];
    self.titleLabel.text = _title;
    [self updateHeaderVisibility];
}

- (void)setSubtitle:(NSString *)subtitle {
    _subtitle = [subtitle copy];
    self.subtitleLabel.text = _subtitle;
    [self updateHeaderVisibility];
}

- (void)setContentInsets:(UIEdgeInsets)contentInsets {
    _contentInsets = contentInsets;
    self.leadingConstraint.constant = contentInsets.left;
    self.trailingConstraint.constant = -contentInsets.right;
    self.topConstraint.constant = contentInsets.top;
    self.bottomConstraint.constant = -contentInsets.bottom;
}

- (void)setHeaderSpacing:(CGFloat)headerSpacing {
    _headerSpacing = MAX(0.0, headerSpacing);
    self.rootStack.spacing = _headerSpacing;
}

- (void)updateHeaderVisibility {
    BOOL hasHeader = self.title.length > 0 || self.subtitle.length > 0;
    self.headerStack.hidden = !hasHeader;
    self.titleLabel.hidden = self.title.length == 0;
    self.subtitleLabel.hidden = self.subtitle.length == 0;
}

@end
