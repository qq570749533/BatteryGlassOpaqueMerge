// BatteryGlassOpaqueMerge 共享：偏好缓存 + 窗口枚举（两模块共用一份，避免重复）
#import <UIKit/UIKit.h>

BOOL BGOEffectsOn(void);
void BGOInvalidateEffectsCache(void);
NSArray<UIWindow *> *BGOAllWindows(void);
void BGOQPBatteryGlassInit(void);
void BGOPopupOpaqueInit(void);
