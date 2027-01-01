ARCHS = arm64 arm64e
TARGET = iphone:clang:latest:16.1
THEOS_PACKAGE_SCHEME = rootless

INSTALL_TARGET_PROCESSES = Spotify

TWEAK_NAME = ChromeSpotifyGlass
ChromeSpotifyGlass_FILES = Tweak.xm ChromeTabBarStyler.m ChromeTabGlyphView.m ChromePlaylistAddSongs.x ../Sources/ChromeCore/Audio/ChromeAudioSessionMonitor.mm ../Sources/ChromeGlass/ChromeGlassView.m ../Sources/ChromeGlass/ChromeGlassTabBar.m ../Sources/ChromeCore/Storage/ChromeSharedContainer.m ../Sources/ChromeCore/AutoMix/ChromeAutoMixPlanner.cpp ../Sources/ChromeCore/Audio/ChromeAudioDiagnostics.cpp ../Sources/ChromeCore/Audio/ChromeCrossfeedProcessor.cpp ../Sources/ChromeCore/Audio/ChromeTransitionEnvelope.cpp ../Sources/ChromeCore/Audio/ChromeBS2B.c
ChromeSpotifyGlass_CFLAGS = -fobjc-arc -O2 -I../Sources/ChromeGlass -I../Sources/ChromeCore/Storage -I../Sources/ChromeCore/AutoMix -I../Sources/ChromeCore/Audio -I../vendor/audio-dsp/bs2b/src -I../vendor/audio-dsp/linear -I../vendor/audio-dsp/stretch
ChromeSpotifyGlass_CCFLAGS = -std=c++17 -O2 -I../Sources/ChromeCore/AutoMix -I../Sources/ChromeCore/Audio -I../vendor/audio-dsp/bs2b/src
ChromeSpotifyGlass_FRAMEWORKS = UIKit Foundation QuartzCore AVFAudio
ChromeSpotifyGlass_LDFLAGS = -lc++

include $(THEOS)/makefiles/common.mk
include $(THEOS_MAKE_PATH)/tweak.mk
