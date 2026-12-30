#import "BatteryGlassShared.h"
#include <CoreFoundation/CoreFoundation.h>

// 偏好值短时缓存：高频回调不每帧重读 CFPreferences；开关切换后最多 0.5s 生效。
static BOOL gEffectsCached = NO;
static CFAbsoluteTime gEffectsAt = 0;

BOOL BGOEffectsOn(void) {
    @try {
        CFAbsoluteTime now = CFAbsoluteTimeGetCurrent();
        if (now - gEffectsAt < 0.5) return gEffectsCached;
        CFPropertyListRef v = CFPreferencesCopyAppValue(CFSTR("quickActionEffects"),
                                                         CFSTR("com.mtac.vitreux"));
        gEffectsCached = NO;
        if (v && CFGetTypeID(v) == CFBooleanGetTypeID()) {
            gEffectsCached = CFBooleanGetValue((CFBooleanRef)v);
        }
        if (v) CFRelease(v);
        gEffectsAt = now;
        return gEffectsCached;
    } @catch (id e) { gEffectsAt = CFAbsoluteTimeGetCurrent(); return NO; } // 异常也负缓存 0.5s
}

void BGOInvalidateEffectsCache(void) { gEffectsAt = 0; }

// 线性去重免 NSMutableSet 分配；窗口数少，O(n^2) 可忽略。
NSArray<UIWindow *> *BGOAllWindows(void) {
    NSMutableArray *a = [NSMutableArray array];
    @try {
        for (id scene in [UIApplication sharedApplication].connectedScenes) {
            if ([scene respondsToSelector:@selector(windows)]) {
                for (UIWindow *w in [scene performSelector:@selector(windows)]) {
                    if (w && ![a containsObject:w]) [a addObject:w];
                }
            }
        }
        for (UIWindow *w in [UIApplication sharedApplication].windows) {
            if (w && ![a containsObject:w]) [a addObject:w];
        }
    } @catch (id e) {}
    return a;
}

// 两模块合并为单一 constructor 入口，顺序初始化，少一次主队列投递。
__attribute__((constructor)) static void BatteryGlassOpaqueMergeInit(void) {
    @try {
        dispatch_async(dispatch_get_main_queue(), ^{
            @try { BGOQPBatteryGlassInit(); } @catch (id e) {}
            @try { BGOPopupOpaqueInit(); } @catch (id e) {}
        });
    } @catch (id e) {}
}
