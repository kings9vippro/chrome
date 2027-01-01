#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A reusable, public-UIKit glass surface for Chrome-owned screens.
///
/// Uses a system thin-material blur when transparency is allowed and an
/// accessible opaque surface when Reduce Transparency is enabled.
/// This component does not swizzle or hook host-app classes.
@interface ChromeGlassView : UIView

@property (nonatomic, strong, readonly) UIView *contentView;
@property (nonatomic) CGFloat cornerRadius;
@property (nonatomic) BOOL prominent;

- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

/// Re-evaluates the material after an accessibility setting or appearance change.
- (void)refreshMaterial;

@end

NS_ASSUME_NONNULL_END
