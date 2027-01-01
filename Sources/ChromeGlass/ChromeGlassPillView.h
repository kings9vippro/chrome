#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A compact capsule surface for filters, status text, and short labels.
@interface ChromeGlassPillView : ChromeGlassView

@property (nonatomic, copy) NSString *text;
@property (nonatomic, strong, readonly) UILabel *textLabel;
@property (nonatomic) UIEdgeInsets contentInsets;

- (instancetype)initWithText:(NSString *)text NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
