TARGET = iphone:clang:16.5:15.0
ARCHS = arm64e
FINALPACKAGE = 1
THEOS ?= $(HOME)/theos

include $(THEOS)/makefiles/common.mk

TWEAK_NAME = BatteryGlassOpaqueMerge
BatteryGlassOpaqueMerge_FILES = BatteryGlassShared.m QPBatteryGlass.m VitreuxPopupOpaque.m
BatteryGlassOpaqueMerge_CFLAGS = -fno-objc-arc -fno-stack-protector -Wno-deprecated-declarations -Os
BatteryGlassOpaqueMerge_LDFLAGS = -install_name @loader_path/.jbroot/Library/MobileSubstrate/DynamicLibraries/BatteryGlassOpaqueMerge.dylib -dead_strip -Wl,-no_data_const

include $(THEOS)/makefiles/tweak.mk
