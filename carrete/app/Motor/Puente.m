#import "Puente.h"
NSString *intenta(void (NS_NOESCAPE ^que)(void)) { @try { que(); return nil; } @catch (NSException *e) { return e.reason ?: e.name; } }
