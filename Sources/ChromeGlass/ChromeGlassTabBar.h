#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

/// A glass-backed tab selector. Emits UIControlEventValueChanged when selection changes.
/// The control composes ChromeGlassView rather than inheriting from UIView.
@interface ChromeGlassTabBar : UIControl

@property (nonatomic, copy) NSArray<NSString *> *items;
@property (nonatomic) NSUInteger selectedIndex;
@property (nonatomic, strong) UIColor *selectedTintColor;
@property (nonatomic, readonly) NSArray<UIButton *> *itemButtons;
@property (nonatomic) UIEdgeInsets contentInsets;
@property (nonatomic) CGFloat itemSpacing;

- (instancetype)initWithItems:(NSArray<NSString *> *)items NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
