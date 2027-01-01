#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A reusable glass-backed control. Sends the standard UIControl touch-up events.
@interface ChromeGlassButton : UIControl

@property (nonatomic, copy) NSString *title;
@property (nonatomic) UIEdgeInsets contentInsets;
@property (nonatomic) CGFloat cornerRadius;
@property (nonatomic, getter=isProminent) BOOL prominent;
@property (nonatomic, strong, readonly) UILabel *titleLabel;
@property (nonatomic, strong, readonly) ChromeGlassView *glassView;

- (instancetype)initWithTitle:(NSString *)title cornerRadius:(CGFloat)cornerRadius NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
