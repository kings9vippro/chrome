#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

typedef NS_ENUM(NSInteger, ChromeTabGlyphKind) {
    ChromeTabGlyphKindHome = 0,
    ChromeTabGlyphKindSearch,
    ChromeTabGlyphKindLibrary,
    ChromeTabGlyphKindCreate
};

@interface ChromeTabGlyphView : UIView
- (instancetype)initWithKind:(ChromeTabGlyphKind)kind NS_DESIGNATED_INITIALIZER;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)initWithCoder:(NSCoder *)coder NS_UNAVAILABLE;
- (void)setSelected:(BOOL)selected animated:(BOOL)animated;
@end

NS_ASSUME_NONNULL_END
