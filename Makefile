TARGET := iphone:clang:16.5:15.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = IslandRadiusFix8
IslandRadiusFix8_FILES = Sources/Tweak.xm
IslandRadiusFix8_CFLAGS = -fobjc-arc
IslandRadiusFix8_FRAMEWORKS = UIKit QuartzCore
IslandRadiusFix8_USE_MODULES = 0

include $(THEOS_MAKE_PATH)/tweak.mk

SUBPROJECTS += islandradiusfix8prefs
include $(THEOS_MAKE_PATH)/aggregate.mk
