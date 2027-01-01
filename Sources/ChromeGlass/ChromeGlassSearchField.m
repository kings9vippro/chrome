#import "ChromeGlassSearchField.h"

@interface ChromeGlassSearchField ()
@property (nonatomic, strong) UIImageView *searchIconView;
@property (nonatomic, strong, readwrite) UITextField *textField;
@property (nonatomic, strong) NSLayoutConstraint *leadingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *trailingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *topConstraint;
@property (nonatomic, strong) NSLayoutConstraint *bottomConstraint;
@property (nonatomic, strong) NSLayoutConstraint *textTopConstraint;
@property (nonatomic, strong) NSLayoutConstraint *textBottomConstraint;
@end

@implementation ChromeGlassSearchField

- (instancetype)initWithPlaceholder:(NSString *)placeholder cornerRadius:(CGFloat)cornerRadius {
    self = [super initWithCornerRadius:cornerRadius];
    if (!self) return nil;

    _contentInsets = UIEdgeInsetsMake(9.0, 13.0, 9.0, 13.0);

    _searchIconView = [[UIImageView alloc] initWithImage:[UIImage systemImageNamed:@"magnifyingglass"]];
    _searchIconView.translatesAutoresizingMaskIntoConstraints = NO;
    _searchIconView.tintColor = UIColor.secondaryLabelColor;
    _searchIconView.contentMode = UIViewContentModeScaleAspectFit;
    _searchIconView.accessibilityElementsHidden = YES;

    _textField = [UITextField new];
    _textField.translatesAutoresizingMaskIntoConstraints = NO;
    _textField.borderStyle = UITextBorderStyleNone;
    _textField.font = [UIFont preferredFontForTextStyle:UIFontTextStyleBody];
    _textField.adjustsFontForContentSizeCategory = YES;
    _textField.textColor = UIColor.labelColor;
    _textField.tintColor = UIColor.systemBlueColor;
    _textField.clearButtonMode = UITextFieldViewModeWhileEditing;
    _textField.returnKeyType = UIReturnKeySearch;
    _textField.enablesReturnKeyAutomatically = NO;
    _textField.placeholder = placeholder;
    _textField.accessibilityLabel = placeholder.length ? placeholder : NSLocalizedString(@"Search", nil);

    [self.contentView addSubview:_searchIconView];
    [self.contentView addSubview:_textField];

    _leadingConstraint = [_searchIconView.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:_contentInsets.left];
    _trailingConstraint = [_textField.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-_contentInsets.right];
    _topConstraint = [_searchIconView.topAnchor constraintGreaterThanOrEqualToAnchor:self.contentView.topAnchor constant:_contentInsets.top];
    _bottomConstraint = [_searchIconView.bottomAnchor constraintLessThanOrEqualToAnchor:self.contentView.bottomAnchor constant:-_contentInsets.bottom];
    _textTopConstraint = [_textField.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:_contentInsets.top];
    _textBottomConstraint = [_textField.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-_contentInsets.bottom];

    [NSLayoutConstraint activateConstraints:@[
        _leadingConstraint, _trailingConstraint, _topConstraint, _bottomConstraint,
        [_searchIconView.centerYAnchor constraintEqualToAnchor:self.contentView.centerYAnchor],
        [_searchIconView.widthAnchor constraintEqualToConstant:17.0],
        [_searchIconView.heightAnchor constraintEqualToConstant:17.0],
        [_textField.leadingAnchor constraintEqualToAnchor:_searchIconView.trailingAnchor constant:10.0],
        _textTopConstraint, _textBottomConstraint,
    ]];

    return self;
}

- (void)setText:(NSString *)text {
    self.textField.text = text;
}

- (NSString *)text {
    return self.textField.text;
}

- (void)setPlaceholder:(NSString *)placeholder {
    self.textField.placeholder = placeholder;
    self.textField.accessibilityLabel = placeholder.length ? placeholder : NSLocalizedString(@"Search", nil);
}

- (NSString *)placeholder {
    return self.textField.placeholder;
}

- (void)setContentInsets:(UIEdgeInsets)contentInsets {
    _contentInsets = contentInsets;
    self.leadingConstraint.constant = contentInsets.left;
    self.trailingConstraint.constant = -contentInsets.right;
    self.topConstraint.constant = contentInsets.top;
    self.bottomConstraint.constant = -contentInsets.bottom;
    self.textTopConstraint.constant = contentInsets.top;
    self.textBottomConstraint.constant = -contentInsets.bottom;
}

@end
