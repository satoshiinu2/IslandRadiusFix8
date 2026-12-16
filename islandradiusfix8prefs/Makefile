TARGET := iphone:clang:16.5:15.0
ARCHS = arm64

include $(THEOS)/makefiles/common.mk

BUNDLE_NAME = IslandRadiusFix8Prefs
IslandRadiusFix8Prefs_FILES = IRFPrefsRootListController.m IRFSliderCell.m
IslandRadiusFix8Prefs_CFLAGS = -fobjc-arc
IslandRadiusFix8Prefs_FRAMEWORKS = UIKit CoreGraphics
IslandRadiusFix8Prefs_PRIVATE_FRAMEWORKS = Preferences
IslandRadiusFix8Prefs_INSTALL_PATH = /Library/PreferenceBundles
IslandRadiusFix8Prefs_USE_MODULES = 0

include $(THEOS_MAKE_PATH)/bundle.mk
