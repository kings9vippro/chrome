#import "ChromeSharedContainer.h"
@implementation ChromeSharedContainer
+ (NSURL *)containerURLForGroupIdentifier:(NSString *)groupIdentifier {
 if(groupIdentifier.length==0||![groupIdentifier hasPrefix:@"group."]||[groupIdentifier containsString:@"/"]) return nil;
 return [[NSFileManager defaultManager] containerURLForSecurityApplicationGroupIdentifier:groupIdentifier];
}
@end
