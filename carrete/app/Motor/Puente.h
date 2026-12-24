#import <Foundation/Foundation.h>
#include "motor.h"
/// Ejecuta algo que puede lanzar una excepción de Apple (la cámara lo hace si no le gustan los ajustes) sin que se cierre la app. Devuelve el motivo, o nil.
NSString *_Nullable intenta(void (NS_NOESCAPE ^_Nonnull que)(void));
