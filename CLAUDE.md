# CLAUDE.md

## What this is

A SwiftUI iOS app (iOS 27.3+, iPhone and iPad in portrait and landscape, light and dark mode, following the device appearance until one is chosen in Settings) that currently holds one main feature, **MealPrep**, plus a small **Settings** sheet opened from it. MealPrep is an onboarding flow (Lander → budget → dietary needs → nutritional goals) that ends on a weekly meal plan. Every MealPrep screen, token and value comes from a MealPrep Figma file (Settings has no frame there, so its layout is `assumed`), and the code refers to it throughout ("Figma `Accents/Green`", "Figma \"05 Weekly meal plan\""). A value the Figma file does not give is marked `assumed` in its doc comment. Keep both conventions.

### Design source

Figma file key `TrvHLqhWbrtX3EeY2iArwm`: https://www.figma.com/design/TrvHLqhWbrtX3EeY2iArwm/mealprep_design. All frames are on one page (`0:1`). The Figma tools take the file key and one of these node ids:

| Frame | Node id | Code |
|---|---|---|
| 01 Lander | `1:2` | `LanderView` |
| 02 Budget Selection | `1:3` | `OnboardingStepView` + `BudgetPicker`, laid out by `OnboardingQuestionScreen` |
| 03 Dietary Needs Selection | `1:309` | `OnboardingStepView` + `PreferenceTileGrid` |
| 04 Nutritional Goals Selection | `14:126` | `OnboardingStepView` + `PreferenceTileGrid` |
| 05 Weekly meal plan | `15:181` | `WeeklyMealPlanView`, `DayPlanCard` |
| Components › Button | `1:429` | `DSPrimaryButtonStyle` |
| Components › LoadingBar | `1:199` | `DSProgressBar` |
| Components › Icon | `19:540` | `DSIconButton` |

The day row in "05" reads Mon Tue Thu Wed. That is a slip in the file: the code keeps calendar order.

## Commands

The only scheme is `AIPlayground`. There is no linter or formatter configured. Build and test through the `xcode-test` skill. Its script saves the full log to `$TMPDIR` and prints only the result lines. Here `xcb` stands for `bash .claude/skills/xcode-test/scripts/xcb.sh`, run from the repo root:

```sh
xcb build                                                   # app target only
xcb test                                                    # unit + UI
xcb test -only-testing:AIPlaygroundTests/MealPrepFlowTests
xcb test -only-testing:'AIPlaygroundTests/MealPrepFlowTests/startsWithoutAPlan()'   # Swift Testing needs the "()"
```

The skill lists the other scopes and explains the output. The `run-app` skill builds, launches and screenshots the app on the simulator.

Without the script: `xcodebuild test -project AIPlayground.xcodeproj -scheme AIPlayground -destination 'platform=iOS Simulator,name=iPhone 18 Pro,OS=27.3'`. The destination's `OS` matches the deployment target, so xcodebuild never lands on a same-named simulator with an older runtime, which can't run the app. When the deployment target moves, move it here and in the defaults of `xcb.sh` and `run-app.sh`.

Build for the simulator only. The app target signs manually with the owner's provisioning profiles, so a device build fails on any other setup.

## Project setup that affects how code is written

- `AIPlayground.xcodeproj/project.xcproj` is Xcode 27's text project format. Each target is a synchronized **folder**, so a new `.swift` file or asset under `AIPlayground/`, `AIPlaygroundTests/` or `AIPlaygroundUITests/` joins its target automatically. Do not edit the project file to add files.
- `SWIFT_DEFAULT_ACTOR_ISOLATION = MainActor` is set on the **app target only**. Approachable concurrency is on in every target (Swift 5 language mode). App code is main-actor by default. Test code is not, so mark a new unit test suite `@MainActor`, and each new UI test method, as the existing tests do.
- `MemberImportVisibility` is on in every target: each file must import every module it uses (`import DovetailRouter`, `import UIKit` and so on). A transitive import is not enough.
- Asset symbols are generated. Refer to catalog entries as `Color(.accentsGreen)` or `ImageResource` (`.iconClock`), not by string names.
- The only dependency is **DovetailRouter**, from the owner's own `Dovetail` package (https://github.com/dmytro-ipatii/Dovetail). It replaced `NavigationStack`. The project accepts any version from 0.1.0 up to, but not including, 1.0.0, and `Package.resolved` pins 0.1.0. It is not a widely known library, so read its API instead of guessing it. The README and `DovetailRouter.docc` are in the checkout at `~/Library/Developer/Xcode/DerivedData/AIPlayground-*/SourcePackages/checkouts/Dovetail`, which exists once Xcode has resolved packages.

## Architecture

### Navigation and flow state (`Features/MealPrep`)

- `AIPlaygroundApp` → `ContentView` → `MealPrepRootView`, which owns a single `@Observable MealPrepFlow`.
- The **flow decides, the screen navigates.** `MealPrepFlow.advance(from:)` returns the next `OnboardingStep`, or `nil` when the question is unanswered or was the last one. Each `OnboardingStepView` gets the `Router` from `DovetailRouterView { router in … }`. It pushes the next step with `router.showScreen(.push) { router in … }` and goes back with `router.dismissScreen`.
- After the last question the flow sets `mealPlan`. The root then replaces the onboarding router with a second `DovetailRouterView` holding `WeeklyMealPlanView`, so Back can't reach onboarding. The only way back is Settings › "Reset meal plan": `MealPrepFlow.reset()` clears the answers and the plan, and the root swaps to the Lander.
- **Settings** (`Features/Settings`) is a sheet opened from the plan with `router.showScreen(.sheet)`. `AppearanceSettings` holds the saved light/dark choice (`nil` = follow the device). `AIPlaygroundApp` owns the one instance, shared by all windows. `MealPrepRootView` applies it at the root, and `SettingsView` applies it again inside the sheet. The launch argument `-appearance system` ignores a saved choice; UI tests pass it. See `docs/decisions/0002-settings-and-appearance-override.md`.
- `MealPrepFlow(makePlan:)` takes the plan-generation closure. The default is `MealPlan.sample`, a placeholder until real generation exists. Tests inject their own closure.
- `OnboardingStep` order (from `CaseIterable`) sets both the question order and the progress values (25/50/75%). `PreferenceSelection<Option>` models a "pick any, or the exclusive *None*" answer (`unanswered` / `noPreference` / `options`).
- Money is `Decimal` in EUR and is built from whole cents, never from float literals.

### Design system (`DesignSystem/`)

- **Colors have two tiers.** Primitives live in `Resources/DSColors.xcassets`, one color set per Figma variable (`Accents/Green` → `AccentsGreen`). Semantic roles live in `Tokens/DSColor.swift` (`brand`, `surfaceSubtle`, `textOnBrand`…). Components and screens use **roles only**. To re-theme, point a role at a different primitive.
- **Typography:** apply type with `.dsTextStyle(.title2)` and never `.font(...)` directly. `DSTextStyle` holds the Figma size and weight plus the iOS text style it scales with (`@ScaledMetric`, so Dynamic Type works). `DSTypography.design` switches the font design for the whole app.
- Spacing (`DSSpacing`) has a raw scale plus semantic aliases (`screenHorizontal`, `cardPadding`…). Prefer the aliases. Radius, size, layout and effect tokens follow the same pattern in `Tokens/`.
- Icons are Figma SVGs stored as **template** images in `Resources/DSIcons.xcassets` and exposed through the `DSIcon` enum, so color tokens can tint them. The exception is the Settings gear (`IconSettings`), which is not in Figma and is `assumed`.
- Components carry a `DS` prefix and use the system's own patterns where possible: `.buttonStyle(.dsPrimary)` gets its disabled look from `.disabled()`, and `DSSlider` hands its accessibility to a system `Slider`.
- **Testable geometry lives in pure static functions** apart from the views: `DSSliderMath`, `DSShimmerMath`, `DSVerticalBiasLayout.originY`, `DSProgressBar.clamped`. Put new layout or animation math in the same kind of function so it can be unit-tested.
- Screens place their content two fifths of the way down the free space with `DSVerticalBiasLayout`. `OnboardingQuestionScreen` falls back to a `ScrollView` through `ViewThatFits` when large Dynamic Type no longer fits. `WeeklyMealPlanView` does the same when its header leaves too little room for the day card.
- `Gallery/DesignSystemGallery` is a living catalog shown in Xcode Previews only; the app has no route to it. Add new tokens and components to it.
- **Dark mode** follows the device appearance until Settings overrides it (ADR 0002). Each `DSColors.xcassets` set has an Any and a Dark appearance, except `VibrantLabelsDarkPrimary` and `GraysBlack`, which are fixed. Figma has no dark values, so the dark values are the dark variants of the Apple system colors the Figma variables are named after (`Labels/Primary` → `label`), marked `assumed`. Two roles were re-pointed so they adapt: `surfaceInverse` → `LabelsPrimary`, and `backgroundBrand` → `BackgroundsBrand` (deep green in dark, not in Figma). The shimmer blend comes from `DSEffect.brandShimmerBlendMode(for:)`. The Lander bag has a dark-only cut-out variant in the same imageset. See `docs/decisions/0001-dark-mode.md`.

## Tests

- **Unit tests** (`AIPlaygroundTests`) use Swift Testing (`@Test`, `#expect`, parameterized `arguments:`). `DesignSystemTokenTests` and `DesignSystemResourceTests` pin every token, color-set value (light and dark) and icon to the Figma spec. Changing a token on purpose means updating those expectations too.
- Each test file is named after the area it covers (`MealPrepModelTests`, `MealPrepFlowTests`, `MealPrepFlowUITests`). Add a test to the matching file, or start a new file named the same way.
- Unit tests cover flow logic only. Pushing and popping screens is the router's job and is covered by **UI tests** (`MealPrepFlowUITests`, XCTest).
- UI tests find elements by their **visible English copy** ("Create your meal plan", "Continue", "None", "Bon appetit!") and check the `.isSelected` trait on tiles and day chips. Renaming UI strings or dropping `.accessibilityAddTraits(isSelected ? .isSelected : [])` breaks them.

## Git

- New features and cross-cutting changes (step 1 of the agent workflow below) go on a branch off `main`. The branch is merged back once the before-merge checks pass. Small fixes go straight to `main`.
- A commit message is a single sentence-case line in the past tense: "Replaced NavigationStack with DovetailRouter library", "Added base skills".

## Working with agents

The project's subagents live in `.claude/agents/`. Delegate to them as described below **without asking first**: this instruction is the user's standing request to use them. The main session is the hub. It plans, passes each agent the context it needs, relays results to the user, and never reports a result an agent hasn't returned yet. Agents don't spawn agents.

| Agent | Role |
|---|---|
| `ios-architect` | Designs features and cross-cutting changes, and records ADRs in `docs/decisions/` |
| `ios-tools-researcher` | Compares frameworks, packages, APIs and tools, with sources |
| `ios-developer` | Implements an agreed design, with tests |
| `ios-ai-engineer` | Builds real meal-plan generation (replacing `MealPlan.sample`) |
| `ios-qa-engineer` | Writes and runs tests, and reports bugs without fixing them |
| `ios-design-reviewer` | Writes Figma specs before UI work, and audits fidelity and accessibility after it |
| `ios-security-auditor` | Audits security and privacy (OWASP MASVS) |
| `ios-performance-engineer` | Measures and diagnoses performance |

Workflow:

1. **New feature or cross-cutting change** (navigation, state, persistence, concurrency, a new dependency): run `ios-architect` first. If a new library, framework or service is in question, run `ios-tools-researcher` alongside it. If there is a Figma frame, run `ios-design-reviewer` for a spec.
2. **Build**: `ios-developer`, or `ios-ai-engineer` for plan generation. Give it the architect's design and the design spec.
3. **Verify**: `ios-qa-engineer` after every code change.
4. **Before merge**: run `/code-review`, plus in parallel whichever reviewers apply. Use `ios-security-auditor` if storage, networking, dependencies, entitlements, build-setting plist keys or AI calls changed. Use `ios-performance-engineer` if lists, animations, launch or heavy views changed. Use `ios-design-reviewer` if any UI changed.
5. **Fix loop**: reviewers report and don't edit. Send their findings to `ios-developer`, then run `ios-qa-engineer` again.

Small fixes, questions and one-file edits skip steps 1–2. The main session does them directly, then runs `ios-qa-engineer` if code changed.

### Project skills

Shared procedures live in `.claude/skills/` as skills: `xcode-test` (build and test), `run-app` (simulator launch and screenshots) and `design-system-change` (the files each kind of design-system change touches, plus an audit checklist). Agent prompts hold each agent's role. Skills hold the procedures several agents share.

- Subagents don't inherit skills from the main session. An agent gets a skill only through `skills:` in its frontmatter, which loads the full SKILL.md at startup. Agents with a `tools:` allowlist can't load skills any other way.
- Because a preloaded skill is always in the agent's context, keep each SKILL.md short and put the detail in scripts. Invoke scripts as `bash <path>` from the repo root, so the allow rules in `.claude/settings.json` match.
- Checked-in agents preload project skills only. A plugin skill that isn't installed on a machine is skipped without warning (the figma skills in `ios-design-reviewer` are the one exception).
