#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A glass card with optional heading and a content area for caller-owned views.
@interface ChromeGlassCardView : ChromeGlassView

@property (nonatomic, copy, nullable) NSString *title;
@property (nonatomic, copy, nullable) NSString *subtitle;
@property (nonatomic, strong, readonly) UILabel *titleLabel;
@property (nonatomic, strong, readonly) UILabel *subtitleLabel;
@property (nonatomic, strong, readonly) UIView *bodyView;
@property (nonatomic) UIEdgeInsets contentInsets;
@property (nonatomic) CGFloat headerSpacing;

- (instancetype)initWithTitle:(nullable NSString *)title
                     subtitle:(nullable NSString *)subtitle
                 cornerRadius:(CGFloat)cornerRadius NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
