# Telegram-inspired navigation research

Research date: 2027-01-01

## Sources reviewed

- Telegram iOS source repository: https://github.com/TelegramMessenger/Telegram-iOS
- Apple Human Interface Guidelines — Tab bars: https://developer.apple.com/design/human-interface-guidelines/tab-bars
- Theos rootless packaging: https://theos.dev/docs/Rootless.html
- Theos packaging and filter plists: https://theos.dev/docs/Packaging.html
- Spotify Authorization Code with PKCE: https://developer.spotify.com/documentation/web-api/tutorials/code-pkce-flow
- Apple Authentication Services: https://developer.apple.com/documentation/authenticationservices

## Design takeaways

Telegram's iOS client is a large, custom UIKit/AsyncDisplayKit application; its repository is not a drop-in tab-bar component. The current Apple guidance describes a floating tab bar with a Liquid Glass material on current iOS releases. For iOS 18 compatibility, this project should use UIKit's supported `UITabBarAppearance` and `UIBlurEffect` APIs rather than depend on iOS 26-only Liquid Glass APIs. The implementation keeps native tab item selection and navigation intact and changes only material, corner treatment and adaptive tint.

Apple's guidance recommends tab bars for top-level navigation, keeping labels visible, avoiding overflow and not using tabs for transient actions. The design should therefore use a small number of clearly labelled top-level destinations, maintain each section's navigation state, and keep playback/search actions outside the tab-selection mechanism where possible.

## Scope boundary

The new style is inspired by the clarity and material treatment of Telegram's navigation, not a copy of Telegram's proprietary assets or a claim that Telegram uses this exact implementation. A precise recreation requires a current screenshot and runtime inspection of the target Spotify screen.
