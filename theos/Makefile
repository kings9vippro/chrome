ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.1
THEOS_PACKAGE_SCHEME = rootless

INSTALL_TARGET_PROCESSES = Spotify

TWEAK_NAME = ChromeSpotifyGlass
ChromeSpotifyGlass_FILES = Tweak.xm ChromeBuildIdentity.h ChromeTabBarStyler.m ChromeTabGlyphView.m ChromePlaylistAddSongs.x ../Sources/ChromeGlass/ChromeGlassView.m ../Sources/ChromeGlass/ChromeGlassTabBar.m ../Sources/ChromeCore/Storage/ChromeSharedContainer.m ../Sources/ChromeCore/AutoMix/ChromeAutoMixPlanner.cpp ../Sources/ChromeCore/Audio/ChromeAudioDiagnostics.cpp
ChromeSpotifyGlass_CFLAGS = -fobjc-arc -O2 -I../Sources/ChromeGlass -I../Sources/ChromeCore/Storage -I../Sources/ChromeCore/AutoMix -I../Sources/ChromeCore/Audio
ChromeSpotifyGlass_CCFLAGS = -std=c++17 -O2 -I../Sources/ChromeCore/AutoMix -I../Sources/ChromeCore/Audio
ChromeSpotifyGlass_FRAMEWORKS = UIKit Foundation QuartzCore
ChromeSpotifyGlass_LDFLAGS = -lc++

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/tweak.mk
