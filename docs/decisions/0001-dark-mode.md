# 0001. Dark mode follows the device appearance

## Status

Accepted, 2026-12-31. First ADR, supersedes nothing. Decision 4 is superseded by [0002](0002-settings-and-appearance-override.md): the app follows the device only until an appearance is chosen in Settings.

## Context

The app was light-only. `AIPlaygroundApp` forced `.preferredColorScheme(.light)` because every color set in `DSColors.xcassets` had one appearance. The MealPrep Figma file has no dark frames. Its variables are Apple iOS UI Kit system colors (`Labels/Primary`, `Accents/Green`…), and the Figma variable API only exposes their light values.

Components and screens already use semantic roles only (`DSColor`), so most of the UI adapts once the primitives do. Four places cannot adapt that way: the selected day chip uses `Grays/Black`, which Apple keeps fixed, so it would vanish among black chips. The weekly plan would be a full screen of saturated green. The budget shimmer's `.screen` blend is invisible over white text. The Lander bag PNG is opaque with a white background. Light mode must not change.

## Decision

1. **Asset-catalog appearances.** Each primitive color set gets a `luminosity: dark` entry next to its untouched Any entry. The dark value is the dark variant of the Apple system color that the Figma variable is named after (`label`, `systemGreen`, `secondarySystemBackground`…), read from UIKit on the iOS 27.3 simulator and marked `assumed`. `VibrantLabelsDarkPrimary` and `GraysBlack` are fixed and get no Dark entry. `AccentColor` gets the dark `systemGreen`.
2. **Two roles are re-pointed** at adaptive primitives that have the same light value: `surfaceInverse` → `LabelsPrimary` (white chip in dark), and `backgroundBrand` → a new `BackgroundsBrand` primitive (light #34C759, dark deep green #155228, not in Figma, `assumed`). `brand` stays bright for buttons and progress. Every other role is unchanged.
3. **Shimmer blend depends on the scheme.** The pure function `DSEffect.brandShimmerBlendMode(for: ColorScheme)` returns `.screen` in light (Figma) and `.multiply` in dark (`assumed`).
4. **The forced scheme is removed**, so the app follows the device and switches live.
5. **The Lander bag gets a dark-only cut-out.** The original PNG (added in `4819bf8`) stays the imageset's Any image, untouched. A dark variant, `lander-bag-dark.png`, sits next to it with a `luminosity: dark` appearance. A one-off Swift script that isn't checked in made it from the original: Vision's `VNGenerateForegroundInstanceMaskRequest` mask, eroded by about 4 px (`CIMorphologyMinimum`) to drop the white halo; near-white pixels (`min(r,g,b)` above 225) cleared; and around the background seen between the handles, the remaining white un-mixed against the local bag color. It is an 8-bit sRGB RGBA PNG on the same 1254×1254 canvas, not cropped.
6. **Tests pin both appearances.** Primitives are checked through `UIColor(named:)` resolved per `UITraitCollection`. Roles are checked through `Color.resolve(in:)` with `colorScheme` set. The bag is checked for a transparent corner in dark and an opaque one in light. A UI test walks the flow with `XCUIDevice.shared.appearance = .dark`.

## Alternatives considered

- **Dynamic colors at the role level** (`UIColor(dynamicProvider:)` in `DSColor`): rejected. It would split every value between the catalog and code, pull UIKit into the tokens and bypass the generated asset symbols. Catalog appearances are the native mechanism and already resolve per trait in views, previews and live switches.
- **Bright brand green for the weekly plan in dark**: rejected. A full screen of saturated green glares on a dark display. Deep green keeps the hue, and the white title on #155228 reaches 9.3:1. Black cards separate from it at only about 2.3:1, so they rely on their shape.
- **One cut-out bag for both modes**: rejected. It drops the original's soft shadow and off-white background, so light mode would change. **A designer-supplied dark bag asset**: rejected. None exists in Figma. **A white plate behind the bag**: rejected. It adds an element Figma doesn't have, and it would be a bright block on a dark screen.

## Consequences

- Light mode is pixel-identical: light colors and the light bag image are unchanged, and the existing light expectations in the tests still pass.
- Every dark value is an assumption until Figma has dark frames. When it does, update the color sets and test expectations. A role change then supersedes this ADR.
- A new color primitive needs both appearances, and both are pinned in `DesignSystemResourceTests`. `GraysBlack` stays as the Figma primitive, though no role uses it now.
- Recreating the dark bag means re-running that script on the original from `4819bf8`. A change to the original needs a new dark variant too.
- Known and out of scope: white text on brand green is under 3:1 (2.2:1 light, 2.0:1 dark). Increased Contrast appearances and dark or tinted app icons are not covered.
- The dark UI test changes the simulator-wide appearance and must restore it in a teardown block.
