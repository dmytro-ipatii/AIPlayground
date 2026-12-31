---
name: run-app
description: Use when AIPlayground has to run on the simulator, to see a screen, take a screenshot to compare with Figma, check large Dynamic Type sizes or dark mode, or reproduce a launch or performance problem by hand.
allowed-tools: Bash(bash .claude/skills/run-app/scripts/run-app.sh *)
---

# run-app

`scripts/run-app.sh` builds the app for the simulator into a temp DerivedData folder. Then it installs and launches the app, and if asked, takes a PNG screenshot. It boots the simulator when none is running.

## Commands

Run these from the repo root. `run-app` stands for `bash .claude/skills/run-app/scripts/run-app.sh`:

| Goal | Command |
|---|---|
| Build, install, launch | `run-app` |
| Screenshot | `run-app --screenshot <scratchpad>/lander.png` |
| Screenshot at the largest text size | `run-app --screenshot <scratchpad>/lander-ax5.png --content-size accessibility-extra-extra-extra-large` |
| Screenshot in dark mode | `run-app --screenshot <scratchpad>/lander-dark.png --appearance dark` |
| Pass launch arguments to the app | `run-app --screenshot <png> -- -SomeArgument YES` |

- Sizes run `extra-small` … `extra-extra-extra-large` (standard) and `accessibility-medium` … `accessibility-extra-extra-extra-large`. The default is `large`. For a Dynamic Type check, take one screenshot at `large` and one at `accessibility-extra-extra-extra-large`.
- When taking a screenshot, the status bar is set to 9:41 with full battery to match the Figma frames.
- `--appearance light|dark` sets the simulator's appearance (`simctl ui <udid> appearance`) before launch, and the app follows it. For a dark-mode check, take one screenshot with each.
- With `--appearance` or `--screenshot` the script also passes `-appearance system` to the app, so a light/dark choice saved in the app's Settings can't override the simulator's appearance. To see a saved or fixed choice, pass your own after `--`, such as `-- -appearance dark`. A plain run passes nothing, so the app uses its saved choice.
- The screenshot can show the other appearance, or a system transition, while the script prints the one you asked for. This was seen on a simulator booted for a long time, and once with `--appearance dark` combined with `--content-size`. Then set the appearance first and give it time: `xcrun simctl ui <udid> appearance dark`, wait about 30 s, and run with only `--content-size`. Or use a freshly booted simulator with `DEVICE`.
- The content size, appearance and status bar are restored when the script exits, so later UI tests run at the default size and appearance.
- Write screenshots to the session scratchpad or `$TMPDIR`, never into the repo. Then open the PNG with the Read tool to look at it.
- `DEVICE='iPhone 18 Pro'` and `IOS_VERSION=27.3` pick the simulator and its runtime (the defaults; 27.3 is the deployment target). `SETTLE=5` waits longer before the screenshot, for example while an animation is running.

## Limits

- The app always opens on the **Lander** screen. simctl can't tap, so it can't reach the questions or the weekly plan. For those screens:
  - to check behavior, use a UI test (`MealPrepFlowUITests`), which taps through by visible copy;
  - to see a screen, add an `XCTAttachment(screenshot:)` in a UI test and open it from the `.xcresult`, or check the screen's `#Preview` / `DesignSystemGallery` in Xcode.
  - A launch argument that opens a given screen would need app code. Ask the main session first, because that is a design change.
- A build failure prints the compiler errors and `** BUILD FAILED **`, plus the path to the full log.
- Simulator rendering shows layout and type, not real device performance. Use `xcode-test` performance tests or Instruments for numbers.
