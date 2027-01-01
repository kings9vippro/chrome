#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A horizontal glass toolbar with caller-owned leading and trailing accessory views.
@interface ChromeGlassToolbar : ChromeGlassView

@property (nonatomic, copy, nullable) NSString *title;
@property (nonatomic, copy, nullable) NSString *subtitle;
@property (nonatomic, strong, readonly) UILabel *titleLabel;
@property (nonatomic, strong, readonly) UILabel *subtitleLabel;
@property (nonatomic, strong, readonly) UIStackView *leadingItems;
@property (nonatomic, strong, readonly) UIStackView *trailingItems;
@property (nonatomic) UIEdgeInsets contentInsets;
@property (nonatomic) CGFloat itemSpacing;

- (instancetype)initWithTitle:(nullable NSString *)title
                     subtitle:(nullable NSString *)subtitle
                 cornerRadius:(CGFloat)cornerRadius NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

- (void)addLeadingItem:(UIView *)view;
- (void)addTrailingItem:(UIView *)view;

@end

NS_ASSUME_NONNULL_END
