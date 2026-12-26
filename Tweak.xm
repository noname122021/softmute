#import <UIKit/UIKit.h>
#import <notify.h>
#import <objc/runtime.h>

#define kPrefsPath @"/var/mobile/Library/Preferences/com.noname122021.softmute.plist"
#define kReloadNotif "com.noname122021.softmute.reload"
#define kRingerStateNotif "com.apple.springboard.ringerstate"

@interface SBMediaController : NSObject
+ (id)sharedInstance;
- (void)setRingerMuted:(BOOL)muted;
@end

static BOOL gIgnoreHardware = YES;
static BOOL gSilentMode = NO;

static void loadPrefs(void) {
    NSDictionary *prefs = [NSDictionary dictionaryWithContentsOfFile:kPrefsPath];
    id ign = [prefs objectForKey:@"ignoreHardware"];
    id sil = [prefs objectForKey:@"silentMode"];
    gIgnoreHardware = ign ? [ign boolValue] : YES;
    gSilentMode = sil ? [sil boolValue] : NO;
}

static void applySoftMuteState(void) {
    if (!gIgnoreHardware) return;

    SBMediaController *mc = [objc_getClass("SBMediaController") sharedInstance];
    if (mc && [mc respondsToSelector:@selector(setRingerMuted:)]) {
        [mc setRingerMuted:gSilentMode];
    }

    int token = 0;
    if (notify_register_check(kRingerStateNotif, &token) == NOTIFY_STATUS_OK) {
        notify_set_state(token, gSilentMode ? 0 : 1);
        notify_cancel(token);
        notify_post(kRingerStateNotif);
    }
}

static void reloadCallback(CFNotificationCenterRef center, void *observer,
                           CFStringRef name, const void *object,
                           CFDictionaryRef userInfo) {
    loadPrefs();
    dispatch_async(dispatch_get_main_queue(), ^{
        applySoftMuteState();
    });
}

%hook SpringBoard

// iOS 4-6
- (void)ringerChanged:(int)state {
    if (gIgnoreHardware) return;
    %orig;
}

// iOS 7+
- (void)_ringerChanged:(void *)event {
    if (gIgnoreHardware) return;
    %orig;
}

- (void)applicationDidFinishLaunching:(id)application {
    %orig;
    loadPrefs();
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1.0 * NSEC_PER_SEC)),
                   dispatch_get_main_queue(), ^{
        applySoftMuteState();
    });
}

%end

%ctor {
    loadPrefs();
    CFNotificationCenterAddObserver(
        CFNotificationCenterGetDarwinNotifyCenter(),
        NULL,
        reloadCallback,
        CFSTR(kReloadNotif),
        NULL,
        CFNotificationSuspensionBehaviorDeliverImmediately
    );
}
