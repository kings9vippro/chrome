#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A lightweight glass tab selector. Emits UIControlEventValueChanged when selection changes.
@interface ChromeGlassTabBar : ChromeGlassView

@property (nonatomic, copy) NSArray<NSString *> *items;
@property (nonatomic) NSUInteger selectedIndex;
@property (nonatomic, strong) UIColor *selectedTintColor;
@property (nonatomic, readonly) NSArray<UIButton *> *itemButtons;
@property (nonatomic) UIEdgeInsets contentInsets;
@property (nonatomic) CGFloat itemSpacing;

- (instancetype)initWithItems:(NSArray<NSString *> *)items NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
