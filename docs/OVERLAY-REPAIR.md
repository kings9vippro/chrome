# Overlay repair requirements

The screenshot shows a red-marked overlay crossing the status/header region and the Mini Player / bottom navigation area. The marked red strokes are annotations, not app UI to reproduce.

## Required implementation constraints

1. Do not create a fake Dynamic Island, notch, or persistent top overlay.
2. Do not attach decorative layers to a process-wide `UIWindow` or raise them above system status-bar content.
3. Keep visual effects inside the owning screen's content container and clip to that container.
4. Respect `safeAreaInsets`, tab-bar and Mini Player layout guides; do not hard-code a single device's bottom inset.
5. Keep decorative views non-interactive (`userInteractionEnabled = NO`) so player and tab controls retain hit-testing.
6. Verify both light and dark appearance, compact and large devices, and screens with the Mini Player visible.
7. Prefer Vitrine's existing Glass and view-tree utilities over a duplicate overlay framework.

## Current finding

The reviewed Vitrine source tree does not contain a path named for Dynamic Island or notch. This does not prove there is no equivalent behavior hidden in a generic view hook, but no standalone fake-island module was identified. The user-supplied Spotify IPA is a compiled host app; it does not provide the source of a separate mod to remove.

## Acceptance checklist

- [ ] Status bar time, Wi-Fi and battery remain unobstructed.
- [ ] Profile header and content remain unobstructed.
- [ ] Mini Player title/artwork/actions remain unobstructed.
- [ ] Bottom navigation and home indicator remain unobstructed.
- [ ] Touches pass through decorative effects.
- [ ] No fake Dynamic Island / notch is present.
- [ ] Light and dark mode verified on-device.
