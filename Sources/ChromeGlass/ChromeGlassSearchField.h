#import "ChromeGlassView.h"

NS_ASSUME_NONNULL_BEGIN

/// A compact glass search field backed by a public UIKit text field.
@interface ChromeGlassSearchField : ChromeGlassView

@property (nonatomic, copy, nullable) NSString *text;
@property (nonatomic, copy, nullable) NSString *placeholder;
@property (nonatomic) UIEdgeInsets contentInsets;
@property (nonatomic, strong, readonly) UITextField *textField;

- (instancetype)initWithPlaceholder:(nullable NSString *)placeholder
                       cornerRadius:(CGFloat)cornerRadius NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithCornerRadius:(CGFloat)cornerRadius NS_UNAVAILABLE;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
