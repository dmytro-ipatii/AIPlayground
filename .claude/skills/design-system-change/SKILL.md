---
name: design-system-change
description: Use when adding or changing a color, icon, text style, spacing, radius, size, layout or effect token, or a DS component in AIPlayground's design system, when a Figma spec flags a value with no token yet, or when auditing a diff that touches AIPlayground/DesignSystem.
---

# design-system-change

Each design-system change spans the asset catalog, a token file, the tests that pin it to Figma, and `DesignSystemGallery`. A change is done only when every file in its row is updated. Paths are relative to `AIPlayground/DesignSystem/`. The tests are in `AIPlaygroundTests/`.

## Checklist by change type

| Change | Asset / source | Token / code | Tests that pin it | Gallery (`Gallery/DesignSystemGallery.swift`) |
|---|---|---|---|---|
| **Color primitive** | `Resources/DSColors.xcassets/<Name>.colorset`, named after the Figma variable (`Accents/Green` → `AccentsGreen`). sRGB, hex components, an Any and a Dark appearance. The Dark value is the dark variant of the Apple system color the variable is named after, marked `assumed`. A fixed color has no Dark entry. | none (primitives are never used in views) | `DesignSystemResourceTests.figmaColors`: add `(name, light, dark)` (`dark` is `nil` for a fixed color) with the Figma variable and the dark source in a comment. Both appearances are checked | (shown through its role) |
| **Color role** | an existing primitive | `Tokens/DSColor.swift`: a `static let` under the right `MARK`, doc comment naming the Figma variable | `DesignSystemTokenTests.semanticColorRolesPointAtTheirFigmaPrimitives`: add `(role, DSColor.x, "Primitive")`. It runs in light and dark | `GalleryData.colors` |
| **Icon** | `Resources/DSIcons.xcassets/Icon<Name>.imageset/`: the Figma SVG, plus a `Contents.json` copied from `IconClock` (`template-rendering-intent: template`, `preserves-vector-representation: true`) | `Tokens/DSIcon.swift`: a `case` with a `Figma <layer name>: <purpose>` doc comment, plus its `resource` mapping | `DesignSystemResourceTests.iconExistsAsTintableTemplate` `arguments:`, add `"Icon<Name>"`. `everyIconResolvesFromTheCatalog` covers the case automatically | No icon section yet. The first icon change adds one that loops over `DSIcon.allCases` |
| **Text style** | n/a | `Tokens/DSTypography.swift`: a `DSTextStyle(size:weight:relativeTo:)` with the Figma size and weight, and the iOS text style it scales with | `DesignSystemTokenTests.typeRampMatchesFigma` | `GalleryData.textStyles`, with real copy as the sample |
| **Spacing / radius** | n/a | `Tokens/DSSpacing.swift` / `DSRadius.swift`: a raw scale step, or a **semantic alias** pointing at a step, with a doc comment saying where it is used | `spacingScaleMatchesFigma` / `screenSpacingMatchesFigma` / `radiusScaleMatchesFigma` | `GalleryData.spacing` / `GalleryData.radii` for scale steps |
| **Size / layout / effect** | n/a | `Tokens/DSSize.swift`, `DSLayout.swift`, `DSEffect.swift` | `componentSizesMatchFigma`, `screenSizesMatchFigma`, `shimmerMatchesFigma` | the component section that uses it |
| **DS component** | `Components/DS<Name>.swift` | see the rules below | unit tests for its math, plus a UI test if it changes a flow | a new `GallerySection` in the body list |

Then apply the rules that hold for every change type:

- A value the Figma frame does not give gets `assumed` in its doc comment, saying what was assumed.
- Prefer an alias over adding a raw step. Add a raw step only when Figma uses a value that no step has.
- An asset is referenced by its generated symbol (`Color(.accentsGreen)`, `.iconClock`), never by a string.
- An image that needs its own dark look gets a dark variant in the same imageset: a second entry with `"appearances": [{"appearance": "luminosity", "value": "dark"}]`. Leave the Any image untouched so light mode doesn't change, and pin the variant in `DesignSystemResourceTests` (see `landerArtworkHasATransparentBackgroundInDark`).
- Changing an existing token's value is a Figma change: update its test expectation in the same diff, and say so in the report.

## Rules for a DS component

- Name it `DS<Name>`. It uses only `DSColor` roles, `.dsTextStyle(…)` (never `.font`), token spacing, radius and sizes, and `DSIcon`.
- Use the system's own patterns: a `ButtonStyle` that reads `isEnabled` instead of an `isDisabled` parameter, and system controls for accessibility, as `DSSlider` uses `Slider`.
- Put geometry or animation math in a pure static function (`DS<Name>Math`, like `DSSliderMath`, `DSShimmerMath`) and unit-test it in `DesignSystemBehaviorTests`.
- A selectable control sets `.accessibilityAddTraits(isSelected ? .isSelected : [])`. Icon-only buttons get an accessibility label. Animations check `accessibilityReduceMotion`.
- It scales with Dynamic Type: no fixed heights that clip text. Use `@ScaledMetric` or let the content size itself.

## Finishing

1. Run `xcb test -only-testing:AIPlaygroundTests/DesignSystemTokenTests -only-testing:AIPlaygroundTests/DesignSystemResourceTests -only-testing:AIPlaygroundTests/DesignSystemBehaviorTests` with the `xcode-test` skill, then the full suite.
2. For a visible change, look at the Gallery `#Preview` or use the `run-app` skill.

## Audit checklist (for reviewing a diff)

For each changed file under `DesignSystem/` or each new view, check:

- [ ] No literal colors, `Color(red:…)`, `Color("…")`, primitives (`Color(.accentsGreen)`) or `.font(` in components or screens.
- [ ] No literal spacing or radius numbers where a token exists. Aliases are used over raw steps.
- [ ] Icons come from `DSIcon`, and assets are referenced by generated symbol, never by a string name.
- [ ] Every new token, role or icon has its test expectation and its Gallery entry. Every changed value has an updated expectation.
- [ ] Every new color set has a Dark appearance, or is fixed on purpose, and both appearances are pinned in the tests.
- [ ] New SVG imagesets are templates (`template-rendering-intent: template`).
- [ ] Doc comments name the Figma variable or layer, or say `assumed`.
- [ ] New math sits in a pure static function with tests. Selectable controls keep the `.isSelected` trait.
