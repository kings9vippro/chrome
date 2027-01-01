#import <Foundation/Foundation.h>
NS_ASSUME_NONNULL_BEGIN
/// Resolves an explicitly configured App Group owned by the final signed app.
@interface ChromeSharedContainer : NSObject
+ (nullable NSURL *)containerURLForGroupIdentifier:(NSString *)groupIdentifier NS_SWIFT_NAME(containerURL(forGroupIdentifier:));
@end
NS_ASSUME_NONNULL_END
