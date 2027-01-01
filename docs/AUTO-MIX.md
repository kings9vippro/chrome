# AutoMix transition planning

## Current implementation

ChromeCore's AutoMix planner creates a bounded transition plan from caller-supplied track timing metadata:

- Track duration, BPM and beat offset.
- Optional outgoing outro and incoming intro cue positions.
- Configurable fade window and maximum tempo ratio.
- Normalized energy values for transition selection.

When beat alignment is enabled, the planner independently advances both deck start cues to their next beat. It then recomputes the available duration on each track and rejects transitions shorter than 0.5 seconds. This prevents an aligned cue near a track boundary from creating a transition that overruns the source.

When beat alignment is disabled, the caller's intro/outro cues are preserved. Missing BPM metadata does not prevent planning; that deck retains its supplied cue.

## Safety and validation

The planner rejects invalid track durations and tempo ratios outside the configured limit. Non-finite cue and energy values are normalized to safe fallbacks, and all accepted transitions are bounded by both track durations.

Regression tests cover:

- Independent beat alignment for outgoing and incoming decks.
- Alignment-disabled cue preservation.
- Tempo mismatch rejection.
- Short intro/outro windows and track-boundary bounds.
- Non-finite beat offsets and energy values.

## Integration boundary

This module is a deterministic planning component only. It does not read Spotify playback metadata, schedule a second deck, modify Spotify's audio graph, or claim live crossfade execution. A Spotify-version-specific metadata adapter and verified playback/render integration are still required before AutoMix can be described as an active playback feature.
