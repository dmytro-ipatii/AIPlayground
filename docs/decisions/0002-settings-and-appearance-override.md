# 0002. Settings sheet, saved appearance override and plan reset

## Status

Accepted, 2026-12-31. Supersedes decision 4 of [0001](0001-dark-mode.md) ("the app follows the device"). The rest of 0001 stands.

## Context

Once a meal plan existed there was no way back to the start, and the appearance could only be changed for the whole device. The weekly plan gets a gear button that opens a Settings sheet with a "Dark mode" switch and "Reset meal plan". Figma has no frame for it, so its layout is `assumed`.

The user decided: one switch, with the app following the device until it is first used; the choice is remembered and survives a reset; a reset asks first, then shows the Lander with every answer cleared.

The plan screen had no router. DovetailRouter 0.1.0 wraps a sheet's content in its own `NavigationStack` and exposes neither an `onDismiss` nor a way back to the root of a stack.

## Decision

1. **The override is a model, not view state.** `AppearanceSettings` (`@Observable`) holds an optional choice, light or dark. `nil` means follow the device. `AIPlaygroundApp` owns the only instance and passes it down to `MealPrepRootView`, so on iPad every window shares it: one instance per window would go stale, because the stored value is read only at init. `MealPrepFlow` stays separate, one per window, so a reset can't touch the appearance.
2. **It is stored in `UserDefaults`** as a string under `appearance`. The value is read once, at init, and an unknown value reads as `nil`. After that the in-memory choice is the truth, and a change is written through. The defaults are injected for tests. `PrivacyInfo.xcprivacy` declares the use (reason `CA92.1`).
3. **`preferredColorScheme` is applied twice**, at the root and inside `SettingsView`, because it only reaches the nearest enclosing presentation. The sheet's closure captures the `AppearanceSettings` object, never a value read from it, so an open sheet updates live.
4. **The plan gets its own `DovetailRouterView`**, and Settings opens with `showScreen(.sheet)`. Onboarding keeps a separate router, so swapping the two still discards the onboarding stack.
5. **The flow resets, the root swaps.** `MealPrepFlow.reset()` clears the answers and the plan. On confirmation the sheet's router dismisses the sheet, and the flow resets from the sheet content's `onDisappear`. Resetting in the same action removed the plan under the sheet and cut its dismissal short. The transitions are asymmetric: the plan enters and leaves on the trailing side, onboarding on the leading side.
6. **The sheet doesn't adapt in compact height** (`presentationCompactAdaptation(.none)`). By default a sheet becomes a full-screen cover on an iPhone in landscape, and Settings has no close button.

## Alternatives considered

- **`@AppStorage`**: rejected. It re-reads the defaults, so with a launch argument in place, which shadows the stored value, the switch would do nothing. It also puts the decision in a view.
- **SwiftUI's own `.sheet` on the plan**: a close call, because it has `onDismiss`. Rejected to keep one navigation mechanism. It is the fallback if resetting from `onDisappear` proves unreliable.
- **A three-way System / Light / Dark picker**: rejected by the user in favor of one switch.

## Consequences

- After the switch is used, the app can't return to following the device without being reinstalled. A "System" option would only need a new control, since the model already has `nil`.
- The launch screen is drawn by the system, so it follows the device even when the saved choice differs.
- `-appearance system` as a launch argument makes the app start in the device appearance, whatever is stored. UI tests and `run-app.sh` screenshots rely on it. It shadows the stored value but doesn't block writes, so a test that uses the switch still leaves a saved choice on the simulator.
- A reset can't be undone. The plan itself is still not stored: every launch starts at the Lander.
- The gear's row makes the plan's header taller. When less than `DSSize.dayCardMinHeight` (scaled with the text size) is left for the day card, the whole plan scrolls instead, through `ViewThatFits`.
- When plan generation becomes asynchronous, `reset()` must also cancel a generation in progress.
