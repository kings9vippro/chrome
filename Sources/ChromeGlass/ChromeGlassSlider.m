#import "ChromeGlassSlider.h"

@interface ChromeGlassSlider ()
@property (nonatomic, strong, readwrite) UISlider *slider;
@end

@implementation ChromeGlassSlider

- (instancetype)initWithMinimumValue:(float)minimumValue
                        maximumValue:(float)maximumValue
                               value:(float)value
                        cornerRadius:(CGFloat)cornerRadius {
    self = [super initWithCornerRadius:cornerRadius];
    if (!self) return nil;

    _slider = [UISlider new];
    _slider.translatesAutoresizingMaskIntoConstraints = NO;
    _slider.minimumValue = minimumValue;
    _slider.maximumValue = MAX(minimumValue, maximumValue);
    _slider.value = MIN(_slider.maximumValue, MAX(_slider.minimumValue, value));
    [_slider addTarget:self action:@selector(sliderValueChanged:) forControlEvents:UIControlEventValueChanged];
    [self.contentView addSubview:_slider];

    [NSLayoutConstraint activateConstraints:@[
        [_slider.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:14.0],
        [_slider.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-14.0],
        [_slider.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:10.0],
        [_slider.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-10.0],
    ]];
    return self;
}

- (float)minimumValue {
    return self.slider.minimumValue;
}

- (void)setMinimumValue:(float)value {
    self.slider.minimumValue = value;
    if (self.slider.maximumValue < value) self.slider.maximumValue = value;
    self.slider.value = MAX(value, self.slider.value);
}

- (float)maximumValue {
    return self.slider.maximumValue;
}

- (void)setMaximumValue:(float)value {
    self.slider.maximumValue = MAX(self.slider.minimumValue, value);
    self.slider.value = MIN(self.slider.maximumValue, self.slider.value);
}

- (float)value {
    return self.slider.value;
}

- (void)setValue:(float)value {
    [self setValue:value animated:NO];
}

- (void)setValue:(float)value animated:(BOOL)animated {
    float clamped = MIN(self.slider.maximumValue, MAX(self.slider.minimumValue, value));
    [self.slider setValue:clamped animated:animated];
}

- (void)sliderValueChanged:(UISlider *)sender {
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}

@end

NS_ASSUME_NONNULL_END
