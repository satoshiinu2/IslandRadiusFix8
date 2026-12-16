#import <UIKit/UIKit.h>
#import <QuartzCore/QuartzCore.h>

// IslandRadiusFix8
//
// On devices without a hardware Dynamic Island (e.g. iPhone 8 with
// VisibleIsland), SpringBoard's SystemAperture sets the expanded
// presentation's corner radius to half its height, so the expanded
// island becomes a capsule instead of the rounded rectangle seen on
// island hardware (where the radius is capped at about 44 pt).
//
// This tweak hooks -[CALayer setCornerRadius:] in SpringBoard and
// caps the radius for the views that make up the aperture
// presentation. Clamping at set time, inside the layout flow, is
// essential: rewriting the radius from outside afterwards crashes
// SpringBoard (verified with Frida on iOS 16.7.11).

static NSString *const IRFPrefsDomain = @"com.satoshiinu.islandradiusfix8";
static NSString *const IRFPrefsChangedNotification = @"com.satoshiinu.islandradiusfix8/prefschanged";

static const CGFloat IRFDefaultCapRadius = 44.0;
static const CGFloat IRFMaxCapRadius = 80.0;

static BOOL IRFEnabled = YES;
static CGFloat IRFCapRadius = IRFDefaultCapRadius;

static NSDictionary *IRFLoadPrefsDictionary(void) {
    NSString *fileName = [IRFPrefsDomain stringByAppendingPathExtension:@"plist"];
    NSArray<NSString *> *paths = @[
        [@"/var/jb/var/mobile/Library/Preferences" stringByAppendingPathComponent:fileName],
        [@"/var/mobile/Library/Preferences" stringByAppendingPathComponent:fileName],
    ];
    NSMutableDictionary *merged = [NSMutableDictionary dictionary];
    for (NSString *path in paths) {
        NSDictionary *fromFile = [NSDictionary dictionaryWithContentsOfFile:path];
        if (fromFile.count > 0) {
            [merged addEntriesFromDictionary:fromFile];
            break;
        }
    }
    NSDictionary *fromSuite = [[[NSUserDefaults alloc] initWithSuiteName:IRFPrefsDomain] dictionaryRepresentation];
    [merged addEntriesFromDictionary:fromSuite];
    return merged;
}

static void IRFReloadPrefs(void) {
    NSDictionary *prefs = IRFLoadPrefsDictionary();

    NSNumber *enabled = prefs[@"enabled"];
    IRFEnabled = enabled ? enabled.boolValue : YES;

    NSNumber *cap = prefs[@"capRadius"];
    CGFloat value = cap ? (CGFloat)cap.doubleValue : IRFDefaultCapRadius;
    IRFCapRadius = MIN(MAX(value, 0.0), IRFMaxCapRadius);
}

static void IRFPrefsChanged(CFNotificationCenterRef center, void *observer, CFStringRef name, const void *object, CFDictionaryRef userInfo) {
    IRFReloadPrefs();
}

// Views that make up the expanded SystemAperture presentation, as
// observed on iOS 16.7.11: the container, its content view, the
// backdrop/keyline views and the gain map views all receive a corner
// radius of half the presentation height.
static BOOL IRFIsApertureClassName(NSString *className) {
    static NSSet<NSString *> *classNames = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        classNames = [NSSet setWithArray:@[
            @"SBSystemApertureContainerView",
            @"_SBSystemApertureContainerViewContentView",
            @"_UILumaTrackingBackdropView",
            @"_SBAdaptiveKeyLineBackdropView",
            @"_SBSystemApertureGainMapView",
            @"_SBGainMapView",
        ]];
    });
    return [classNames containsObject:className];
}

// Plain UIViews inside the aperture hierarchy also carry the large
// radius. They are only clamped when they actually live under an
// SBSystemApertureWindow, so unrelated SpringBoard UI is untouched.
static BOOL IRFIsInApertureWindow(UIView *view) {
    for (UIView *current = view; current != nil; current = current.superview) {
        if ([NSStringFromClass([current class]) containsString:@"SystemApertureWindow"]) {
            return YES;
        }
    }
    return NO;
}

%hook CALayer

- (void)setCornerRadius:(CGFloat)radius {
    if (IRFEnabled && radius > IRFCapRadius) {
        id delegate = self.delegate;
        if ([delegate isKindOfClass:[UIView class]]) {
            UIView *view = (UIView *)delegate;
            if (IRFIsApertureClassName(NSStringFromClass([view class])) ||
                ([view isMemberOfClass:[UIView class]] && IRFIsInApertureWindow(view))) {
                radius = IRFCapRadius;
            }
        }
    }
    %orig(radius);
}

%end

%ctor {
    IRFReloadPrefs();
    CFNotificationCenterAddObserver(CFNotificationCenterGetDarwinNotifyCenter(), NULL, IRFPrefsChanged, (CFStringRef)IRFPrefsChangedNotification, NULL, CFNotificationSuspensionBehaviorDeliverImmediately);
}
