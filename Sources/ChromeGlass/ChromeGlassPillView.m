#import "ChromeGlassPillView.h"

@interface ChromeGlassPillView ()
@property (nonatomic, strong, readwrite) UILabel *textLabel;
@property (nonatomic, strong) NSLayoutConstraint *textLeading;
@property (nonatomic, strong) NSLayoutConstraint *textTrailing;
@property (nonatomic, strong) NSLayoutConstraint *textTop;
@property (nonatomic, strong) NSLayoutConstraint *textBottom;
@end

@implementation ChromeGlassPillView

- (instancetype)initWithText:(NSString *)text {
    self = [super initWithCornerRadius:999.0];
    if (!self) return nil;

    _text = [text copy];
    _contentInsets = UIEdgeInsetsMake(6.0, 12.0, 6.0, 12.0);

    _textLabel = [UILabel new];
    _textLabel.translatesAutoresizingMaskIntoConstraints = NO;
    _textLabel.text = _text;
    _textLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleCaption1];
    _textLabel.adjustsFontForContentSizeCategory = YES;
    _textLabel.textColor = UIColor.labelColor;
    _textLabel.textAlignment = NSTextAlignmentCenter;
    _textLabel.numberOfLines = 1;
    [self.contentView addSubview:_textLabel];

    _textLeading = [_textLabel.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:_contentInsets.left];
    _textTrailing = [_textLabel.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-_contentInsets.right];
    _textTop = [_textLabel.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:_contentInsets.top];
    _textBottom = [_textLabel.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-_contentInsets.bottom];
    [NSLayoutConstraint activateConstraints:@[_textLeading, _textTrailing, _textTop, _textBottom]];

    self.isAccessibilityElement = YES;
    self.accessibilityLabel = _text;
    return self;
}

- (void)setText:(NSString *)text {
    _text = [text copy];
    self.textLabel.text = _text;
    self.accessibilityLabel = _text;
    [self invalidateIntrinsicContentSize];
}

- (void)setContentInsets:(UIEdgeInsets)contentInsets {
    _contentInsets = contentInsets;
    self.textLeading.constant = contentInsets.left;
    self.textTrailing.constant = -contentInsets.right;
    self.textTop.constant = contentInsets.top;
    self.textBottom.constant = -contentInsets.bottom;
    [self invalidateIntrinsicContentSize];
}

- (CGSize)intrinsicContentSize {
    CGSize size = [self.textLabel intrinsicContentSize];
    return CGSizeMake(ceil(size.width + self.contentInsets.left + self.contentInsets.right),
                      ceil(size.height + self.contentInsets.top + self.contentInsets.bottom));
}

@end
