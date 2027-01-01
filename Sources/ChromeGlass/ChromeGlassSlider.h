#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A glass container for the native, accessible UIKit slider.
@interface ChromeGlassSlider : ChromeGlassView

@property (nonatomic, strong, readonly) UISlider *slider;
@property (nonatomic) float minimumValue;
@property (nonatomic) float maximumValue;
@property (nonatomic) float value;

- (instancetype)initWithMinimumValue:(float)minimumValue
                        maximumValue:(float)maximumValue
                               value:(float)value
                        cornerRadius:(CGFloat)cornerRadius NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

- (void)setValue:(float)value animated:(BOOL)animated;

@end

NS_ASSUME_NONNULL_END
