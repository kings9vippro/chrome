#import "ChromeGlassSwitch.h"

@interface ChromeGlassSwitch ()
@property (nonatomic, strong, readwrite) UISwitch *switchControl;
@end

@implementation ChromeGlassSwitch

- (instancetype)initWithOn:(BOOL)isOn cornerRadius:(CGFloat)cornerRadius {
    self = [super initWithCornerRadius:cornerRadius];
    if (!self) return nil;

    _switchControl = [UISwitch new];
    _switchControl.translatesAutoresizingMaskIntoConstraints = NO;
    [_switchControl setOn:isOn animated:NO];
    [_switchControl addTarget:self action:@selector(switchValueChanged:) forControlEvents:UIControlEventValueChanged];
    [self.contentView addSubview:_switchControl];

    [NSLayoutConstraint activateConstraints:@[
        [_switchControl.leadingAnchor constraintEqualToAnchor:self.contentView.leadingAnchor constant:12.0],
        [_switchControl.trailingAnchor constraintEqualToAnchor:self.contentView.trailingAnchor constant:-12.0],
        [_switchControl.topAnchor constraintEqualToAnchor:self.contentView.topAnchor constant:8.0],
        [_switchControl.bottomAnchor constraintEqualToAnchor:self.contentView.bottomAnchor constant:-8.0],
    ]];
    return self;
}

- (BOOL)isOn {
    return self.switchControl.isOn;
}

- (void)setOn:(BOOL)on {
    [self setOn:on animated:NO];
}

- (void)setOn:(BOOL)on animated:(BOOL)animated {
    [self.switchControl setOn:on animated:animated];
}

- (void)switchValueChanged:(UISwitch *)sender {
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}

@end

NS_ASSUME_NONNULL_END
