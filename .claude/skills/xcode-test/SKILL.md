---
name: xcode-test
description: Use when building AIPlayground, running its unit or UI tests, checking that a change compiles or a test passes, or reporting test results. Use it instead of calling xcodebuild directly, whose log runs to hundreds of lines.
allowed-tools: Bash(bash .claude/skills/xcode-test/scripts/xcb.sh *)
---

# xcode-test

Run every build and test through `scripts/xcb.sh`. It calls xcodebuild with the project, scheme and simulator from CLAUDE.md. It saves the full log to a temp file and prints only the lines that carry the result.

## Commands

Run these from the repo root. `xcb` stands for `bash .claude/skills/xcode-test/scripts/xcb.sh`:

| Goal | Command |
|---|---|
| App compiles | `xcb build` |
| App and tests compile, nothing runs | `xcb build-for-testing` |
| Full suite (unit + UI) | `xcb test` |
| One target | `xcb test -only-testing:AIPlaygroundTests` |
| One suite | `xcb test -only-testing:AIPlaygroundTests/MealPrepFlowTests` |
| One Swift Testing test (needs the `()`) | `xcb test -only-testing:'AIPlaygroundTests/MealPrepFlowTests/startsWithoutAPlan()'` |
| One UI test | `xcb test -only-testing:AIPlaygroundUITests/MealPrepFlowUITests/testBackReturnsToThePreviousScreen` |

- `build` compiles the app target only. A broken test file shows up only with `build-for-testing` or `test`.
- Unit tests take about 10 s and the UI tests about 35 s. Run the narrowest scope first. Run the full suite before you report a change to shared code.
- `DESTINATION='platform=iOS Simulator,name=…'` picks another simulator.

## Reading the output

```
xcodebuild test  (destination: platform=iOS Simulator,name=iPhone 18 Pro)
full log: /var/folders/…/T/aiplayground-xcb-20261229-102022-18147.log
Swift Testing: ✔ Test run with 54 tests in 9 suites passed after 0.041 seconds.
XCTest: Executed 3 tests, with 0 failures (0 unexpected) in 32.921 (32.937) seconds
Swift Testing: ✔ Test run with 1 test in 1 suite passed after 3.936 seconds.
** TEST SUCCEEDED **
exit status: 0
```

| Line | Meaning |
|---|---|
| `Swift Testing: ✔/✘ Test run with N tests…` | One per test target that has Swift Testing tests, in either order: the unit tests (54 today) and the template `example()` in the UI target (1). |
| `XCTest: Executed N tests, with F failures` | The XCTest UI tests. A count of 0 is hidden, because it is the empty XCTest summary of the unit target. |
| `✘ Test x() recorded an issue at File.swift:5:9: Expectation failed: …` | A Swift Testing failure, with its location and the failed expectation. |
| `File.swift:5: error: -[Class testX] : XCTAssert… failed` and `Test Case '…' failed` | An XCTest failure. |
| `File.swift:5:22: error: …` | A compiler error. Repeats are removed and only the first 40 are shown. |
| `** TEST/BUILD SUCCEEDED/FAILED **`, `exit status: N` | The verdict. The script exits with xcodebuild's status. |

When you report results, quote these lines exactly as printed.

## When to open the full log

The path is on the second line. Search it with grep instead of reading it whole. Open it only when:

- the verdict is FAILED but no `✘`, `error:` or `Test Case … failed` line explains why. That points to a crash, a simulator or signing problem, or a runner timeout. Grep for `crash`, `Restarting after unexpected exit` and `Testing failed:`.
- you need compiler warnings, which are not printed.
- the output says errors or failures were cut off.

Logs are written to `$TMPDIR`, never to the repo.
