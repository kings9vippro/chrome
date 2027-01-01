#import "ChromeGlassTabBar.h"
#import "ChromeGlassView.h"

@interface ChromeGlassTabBar ()
@property (nonatomic, strong) ChromeGlassView *glassView;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UIStackView *itemsStack;
@property (nonatomic, copy, readwrite) NSArray<UIButton *> *itemButtons;
@property (nonatomic, strong) NSMutableArray<UIButton *> *mutableButtons;
@property (nonatomic, strong) NSLayoutConstraint *leadingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *trailingConstraint;
@property (nonatomic, strong) NSLayoutConstraint *topConstraint;
@property (nonatomic, strong) NSLayoutConstraint *bottomConstraint;
@end

@implementation ChromeGlassTabBar

- (instancetype)initWithItems:(NSArray<NSString *> *)items {
    self = [super initWithFrame:CGRectZero];
    if (!self) return nil;

    _items = [items copy] ?: @[];
    _selectedIndex = _items.count ? 0 : NSNotFound;
    _contentInsets = UIEdgeInsetsMake(5.0, 5.0, 5.0, 5.0);
    _itemSpacing = 3.0;
    _selectedTintColor = [UIColor colorWithDynamicProvider:^UIColor *(UITraitCollection *traits) {
        return traits.userInterfaceStyle == UIUserInterfaceStyleDark
            ? [UIColor colorWithWhite:1.0 alpha:0.16]
            : [UIColor colorWithWhite:0.0 alpha:0.08];
    }];
    self.backgroundColor = UIColor.clearColor;
    self.isAccessibilityElement = NO;

    _glassView = [[ChromeGlassView alloc] initWithCornerRadius:999.0];
    _glassView.translatesAutoresizingMaskIntoConstraints = NO;
    [self addSubview:_glassView];
    [NSLayoutConstraint activateConstraints:@[
        [_glassView.leadingAnchor constraintEqualToAnchor:self.leadingAnchor],
        [_glassView.trailingAnchor constraintEqualToAnchor:self.trailingAnchor],
        [_glassView.topAnchor constraintEqualToAnchor:self.topAnchor],
        [_glassView.bottomAnchor constraintEqualToAnchor:self.bottomAnchor]
    ]];
    _contentView = _glassView.contentView;

    _mutableButtons = [NSMutableArray array];
    _itemsStack = [UIStackView new];
    _itemsStack.translatesAutoresizingMaskIntoConstraints = NO;
    _itemsStack.axis = UILayoutConstraintAxisHorizontal;
    _itemsStack.alignment = UIStackViewAlignmentFill;
    _itemsStack.distribution = UIStackViewDistributionFillEqually;
    _itemsStack.spacing = _itemSpacing;
    [_contentView addSubview:_itemsStack];

    _leadingConstraint = [_itemsStack.leadingAnchor constraintEqualToAnchor:_contentView.leadingAnchor constant:_contentInsets.left];
    _trailingConstraint = [_itemsStack.trailingAnchor constraintEqualToAnchor:_contentView.trailingAnchor constant:-_contentInsets.right];
    _topConstraint = [_itemsStack.topAnchor constraintEqualToAnchor:_contentView.topAnchor constant:_contentInsets.top];
    _bottomConstraint = [_itemsStack.bottomAnchor constraintEqualToAnchor:_contentView.bottomAnchor constant:-_contentInsets.bottom];
    [NSLayoutConstraint activateConstraints:@[_leadingConstraint, _trailingConstraint, _topConstraint, _bottomConstraint]];

    [self rebuildButtons];
    return self;
}

- (void)setItems:(NSArray<NSString *> *)items {
    _items = [items copy] ?: @[];
    if (_items.count == 0) _selectedIndex = NSNotFound;
    else if (_selectedIndex >= _items.count) _selectedIndex = 0;
    [self rebuildButtons];
}

- (void)setSelectedIndex:(NSUInteger)selectedIndex {
    if (self.items.count == 0) {
        _selectedIndex = NSNotFound;
    } else if (selectedIndex < self.items.count) {
        _selectedIndex = selectedIndex;
    } else {
        return;
    }
    [self updateSelection];
}

- (void)setSelectedTintColor:(UIColor *)selectedTintColor {
    _selectedTintColor = selectedTintColor;
    [self updateSelection];
}

- (void)setContentInsets:(UIEdgeInsets)contentInsets {
    _contentInsets = contentInsets;
    self.leadingConstraint.constant = contentInsets.left;
    self.trailingConstraint.constant = -contentInsets.right;
    self.topConstraint.constant = contentInsets.top;
    self.bottomConstraint.constant = -contentInsets.bottom;
}

- (void)setItemSpacing:(CGFloat)itemSpacing {
    _itemSpacing = MAX(0.0, itemSpacing);
    self.itemsStack.spacing = _itemSpacing;
}

- (void)rebuildButtons {
    for (UIButton *button in self.mutableButtons) {
        [self.itemsStack removeArrangedSubview:button];
        [button removeFromSuperview];
    }
    [self.mutableButtons removeAllObjects];

    [self.items enumerateObjectsUsingBlock:^(NSString *title, NSUInteger index, BOOL *stop) {
        UIButton *button = [UIButton buttonWithType:UIButtonTypeSystem];
        button.translatesAutoresizingMaskIntoConstraints = NO;
        button.tag = (NSInteger)index;
        button.titleLabel.font = [UIFont preferredFontForTextStyle:UIFontTextStyleSubheadline];
        button.titleLabel.adjustsFontForContentSizeCategory = YES;
        button.titleLabel.numberOfLines = 1;
        button.titleLabel.lineBreakMode = NSLineBreakByTruncatingTail;
        [button setTitle:title forState:UIControlStateNormal];
        [button addTarget:self action:@selector(itemTapped:) forControlEvents:UIControlEventTouchUpInside];
        button.layer.cornerRadius = 999.0;
        button.clipsToBounds = YES;
        button.accessibilityTraits = UIAccessibilityTraitButton;
        [self.itemsStack addArrangedSubview:button];
        [self.mutableButtons addObject:button];
    }];

    self.itemButtons = [self.mutableButtons copy];
    [self updateSelection];
}

- (void)itemTapped:(UIButton *)sender {
    NSUInteger index = (NSUInteger)sender.tag;
    if (index >= self.items.count || index == self.selectedIndex) return;
    self.selectedIndex = index;
    [self sendActionsForControlEvents:UIControlEventValueChanged];
}

- (void)updateSelection {
    [self.mutableButtons enumerateObjectsUsingBlock:^(UIButton *button, NSUInteger index, BOOL *stop) {
        BOOL selected = index == self.selectedIndex;
        button.backgroundColor = selected ? self.selectedTintColor : UIColor.clearColor;
        [button setTitleColor:selected ? UIColor.labelColor : UIColor.secondaryLabelColor forState:UIControlStateNormal];
        button.accessibilityLabel = self.items[index];
        button.accessibilityTraits = UIAccessibilityTraitButton | (selected ? UIAccessibilityTraitSelected : 0);
    }];
}

@end
