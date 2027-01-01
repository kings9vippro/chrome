#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A glass container for the native, accessible UIKit switch.
@interface ChromeGlassSwitch : ChromeGlassView

@property (nonatomic, getter=isOn) BOOL on;
@property (nonatomic, strong, readonly) UISwitch *switchControl;

- (instancetype)initWithOn:(BOOL)isOn cornerRadius:(CGFloat)cornerRadius NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

- (void)setOn:(BOOL)on animated:(BOOL)animated;

@end

NS_ASSUME_NONNULL_END
