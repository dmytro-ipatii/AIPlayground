//
//  DesignSystemGallery.swift
//  AIPlayground
//
//  Living catalog of the MealPrep design system: every token and every
//  component state, rendered from the real token values.
//

import SwiftUI
import UIKit

struct DesignSystemGallery: View {
    @State private var budget = 82.0
    @State private var diet = "Veggie"
    @State private var day = "Mon"
    @State private var progress = 0.25
    /// Swatch labels resolve their hex for the current appearance.
    @Environment(\.self) private var environment

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: DSSpacing.cardSectionGap) {
                Text("MealPrep")
                    .dsTextStyle(.hero)
                    .foregroundStyle(DSColor.textPrimary)
                    .frame(maxWidth: .infinity)

                colorsSection
                typographySection
                scalesSection
                iconsSection
                buttonsSection
                headerSection
                budgetSection
                tilesSection
                mealPlanSection
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.bottom, DSSpacing.cardSectionGap)
        }
        .background(DSColor.backgroundCanvas)
    }

    // MARK: Tokens

    private var colorsSection: some View {
        GallerySection("Colors") {
            ForEach(GalleryData.colors, id: \.role) { token in
                HStack(spacing: DSSpacing.s) {
                    RoundedRectangle(cornerRadius: DSRadius.s)
                        .fill(token.color)
                        .overlay {
                            RoundedRectangle(cornerRadius: DSRadius.s)
                                .strokeBorder(DSColor.borderSubtle, lineWidth: DSSize.borderHairline)
                        }
                        .frame(width: DSSize.dayChipHeight, height: DSSize.dayChipHeight)
                    VStack(alignment: .leading, spacing: DSSpacing.none) {
                        Text(token.role)
                            .dsTextStyle(.bodyEmphasized)
                            .foregroundStyle(DSColor.textPrimary)
                        Text("\(token.primitive) · \(GalleryData.hex(token.color, in: environment))")
                            .dsTextStyle(.caption)
                            .foregroundStyle(DSColor.textSecondary)
                    }
                }
            }
        }
    }

    private var typographySection: some View {
        GallerySection("Typography") {
            ForEach(GalleryData.textStyles, id: \.name) { entry in
                VStack(alignment: .leading, spacing: DSSpacing.none) {
                    Text(entry.sample)
                        .dsTextStyle(entry.style)
                        .foregroundStyle(DSColor.textPrimary)
                        .lineLimit(1)
                        .minimumScaleFactor(DSTypography.minimumScaleFactor)
                    Text("\(entry.name) · \(Int(entry.style.size))pt")
                        .dsTextStyle(.caption)
                        .foregroundStyle(DSColor.textSecondary)
                }
            }
        }
    }

    private var scalesSection: some View {
        GallerySection("Spacing & radius") {
            ForEach(GalleryData.spacing, id: \.name) { entry in
                HStack(spacing: DSSpacing.s) {
                    Text(entry.name)
                        .dsTextStyle(.label)
                        .foregroundStyle(DSColor.textSecondary)
                        .frame(width: DSSize.sliderThumb, alignment: .leading)
                    Capsule()
                        .fill(DSColor.brand)
                        .frame(width: entry.value, height: DSSize.progressHighlightHeight)
                    Text("\(Int(entry.value))")
                        .dsTextStyle(.caption)
                        .foregroundStyle(DSColor.textSecondary)
                }
            }
            HStack(spacing: DSSpacing.m) {
                ForEach(GalleryData.radii, id: \.name) { entry in
                    VStack(spacing: DSSpacing.xxxs) {
                        RoundedRectangle(cornerRadius: entry.value)
                            .fill(DSColor.surfaceSubtle)
                            .frame(width: DSSize.sliderThumb, height: DSSize.sliderThumb)
                        Text("\(entry.name) · \(Int(entry.value))")
                            .dsTextStyle(.caption)
                            .foregroundStyle(DSColor.textSecondary)
                    }
                }
            }
        }
    }

    private var iconsSection: some View {
        GallerySection("Icons") {
            HStack(spacing: DSSpacing.m) {
                ForEach(DSIcon.allCases, id: \.self) { icon in
                    icon.image
                        .resizable()
                        .scaledToFit()
                        .frame(width: DSSize.iconGlyph, height: DSSize.iconGlyph)
                        .foregroundStyle(DSColor.textPrimary)
                }
            }
        }
    }

    // MARK: Components

    private var buttonsSection: some View {
        GallerySection("Button") {
            Button("Continue") {}
                .buttonStyle(.dsPrimary)
            Button("Continue") {}
                .buttonStyle(.dsPrimary)
                .disabled(true)
        }
    }

    private var headerSection: some View {
        GallerySection("Icon button & progress") {
            HStack(spacing: DSSpacing.headerItems) {
                DSIconButton.back {
                    progress = max(progress - 0.25, 0.25)
                }
                DSProgressBar(progress: progress)
            }
            DSProgressBar(progress: 0.5)
            DSProgressBar(progress: 0.75)
            Button("Next step") {
                progress = min(progress + 0.25, 1)
            }
            .buttonStyle(.dsPrimary)
        }
    }

    private var budgetSection: some View {
        GallerySection("Slider") {
            VStack(spacing: DSSpacing.none) {
                Text(budget, format: .currency(code: "EUR").precision(.fractionLength(0)))
                    .dsTextStyle(.display)
                    .foregroundStyle(DSColor.textEmphasis)
                    .contentTransition(.numericText(value: budget))
                    .animation(DSEffect.animation, value: budget)
                    .dsShimmer()
                Text("per week")
                    .dsTextStyle(.subtitle)
                    .foregroundStyle(DSColor.textSecondary)
            }
            .frame(maxWidth: .infinity)
            DSSlider(value: $budget, in: 20...200, step: 1)
                .accessibilityLabel(Text("Weekly budget"))
        }
    }

    private var tilesSection: some View {
        GallerySection("Selection tile") {
            LazyVGrid(
                columns: Array(repeating: GridItem(.flexible(), spacing: DSSpacing.gridGap), count: 2),
                spacing: DSSpacing.gridGap
            ) {
                ForEach(GalleryData.diets, id: \.title) { option in
                    DSSelectionTile(
                        emoji: option.emoji,
                        title: LocalizedStringKey(option.title),
                        isSelected: diet == option.title
                    ) {
                        diet = option.title
                    }
                }
            }
        }
    }

    private var mealPlanSection: some View {
        GallerySection("Info card, day chip, meta label, skeleton") {
            VStack(spacing: DSSpacing.s) {
                DSInfoCard(
                    title: "Est. cost",
                    value: Text(80, format: .currency(code: "EUR").precision(.fractionLength(0))),
                    unit: "/ week"
                )
                HStack(spacing: DSSpacing.inline) {
                    ForEach(GalleryData.days, id: \.self) { name in
                        DSDayChip(title: LocalizedStringKey(name), isSelected: day == name) {
                            day = name
                        }
                    }
                }
                VStack(alignment: .leading, spacing: DSSpacing.cardSectionGap) {
                    Text(day)
                        .dsTextStyle(.title3)
                        .foregroundStyle(DSColor.textPrimary)
                    VStack(alignment: .leading, spacing: DSSpacing.inline) {
                        Text("BBQ Chicken Loaded Jackets")
                            .dsTextStyle(.bodyEmphasized)
                            .foregroundStyle(DSColor.textPrimary)
                        // Inline when it fits; stacked at large Dynamic Type sizes.
                        ViewThatFits(in: .horizontal) {
                            HStack(spacing: DSSpacing.inlineGroup) { metaLabels }
                            VStack(alignment: .leading, spacing: DSSpacing.inline) { metaLabels }
                        }
                    }
                    VStack(alignment: .leading, spacing: DSSpacing.rowGap) {
                        Text("Ingredients")
                            .dsTextStyle(.labelEmphasized)
                            .foregroundStyle(DSColor.textPrimary)
                        ForEach(0..<4, id: \.self) { _ in DSSkeletonLine() }
                    }
                }
                .padding(DSSpacing.cardPadding)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    DSColor.surface,
                    in: UnevenRoundedRectangle(topLeadingRadius: DSRadius.xl, topTrailingRadius: DSRadius.xl)
                )
            }
            .padding(.horizontal, DSSpacing.screenHorizontal)
            .padding(.top, DSSpacing.screenHorizontal)
            .background(DSColor.backgroundBrand, in: RoundedRectangle(cornerRadius: DSRadius.xl))
        }
    }

    @ViewBuilder private var metaLabels: some View {
        DSMetaLabel(icon: .clock, text: Text("25 min"))
        DSMetaLabel(icon: .user, text: Text("2 servings"))
        DSMetaLabel(icon: .cash, text: Text("€4.18 / serving"))
    }
}

// MARK: - Gallery building blocks

private struct GallerySection<Content: View>: View {
    let title: LocalizedStringKey
    @ViewBuilder let content: Content

    init(_ title: LocalizedStringKey, @ViewBuilder content: () -> Content) {
        self.title = title
        self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            Text(title)
                .dsTextStyle(.title3)
                .foregroundStyle(DSColor.textPrimary)
                .accessibilityAddTraits(.isHeader)
            content
        }
    }
}

private enum GalleryData {
    static let colors: [(role: String, primitive: String, color: Color)] = [
        ("brand", "AccentsGreen", DSColor.brand),
        ("backgroundCanvas", "BackgroundsCanvas", DSColor.backgroundCanvas),
        ("backgroundBrand", "BackgroundsBrand", DSColor.backgroundBrand),
        ("surface", "BackgroundsPrimary", DSColor.surface),
        ("surfaceSubtle", "BackgroundsSecondary", DSColor.surfaceSubtle),
        ("surfaceElevated", "BackgroundsSecondaryElevated", DSColor.surfaceElevated),
        ("surfaceInverse", "LabelsPrimary", DSColor.surfaceInverse),
        ("textPrimary", "LabelsPrimary", DSColor.textPrimary),
        ("textSecondary", "LabelsSecondary", DSColor.textSecondary),
        ("textDisabled", "LabelsQuaternary", DSColor.textDisabled),
        ("textEmphasis", "LabelsVibrantPrimary", DSColor.textEmphasis),
        ("textOnBrand", "VibrantLabelsDarkPrimary", DSColor.textOnBrand),
        ("textOnInverse", "BackgroundsPrimary", DSColor.textOnInverse),
        ("borderSubtle", "BackgroundsSecondary", DSColor.borderSubtle),
        ("highlight", "VibrantLabelsDarkPrimary", DSColor.highlight),
    ]

    static let textStyles: [(name: String, style: DSTextStyle, sample: String)] = [
        ("display", .display, "€82"),
        ("hero", .hero, "MealPrep"),
        ("title1", .title1, "Bon appetit!"),
        ("title2", .title2, "Any dietary needs?"),
        ("title3", .title3, "Monday"),
        ("price", .price, "€80"),
        ("button", .button, "Continue"),
        ("subtitle", .subtitle, "per week"),
        ("bodyEmphasized", .bodyEmphasized, "BBQ Chicken Loaded Jackets"),
        ("body", .body, "Est. cost"),
        ("labelEmphasized", .labelEmphasized, "Ingredients"),
        ("label", .label, "Mon Tue Wed"),
        ("caption", .caption, "25 min · 2 servings"),
        ("emojiLarge", .emojiLarge, "🍎🥕🌽"),
        ("emojiMedium", .emojiMedium, "🌱🐟🥛"),
    ]

    static let spacing: [(name: String, value: CGFloat)] = [
        ("xxxs", DSSpacing.xxxs), ("xxs", DSSpacing.xxs), ("xs", DSSpacing.xs), ("s", DSSpacing.s),
        ("m", DSSpacing.m), ("l", DSSpacing.l), ("xl", DSSpacing.xl), ("xxl", DSSpacing.xxl),
        ("xxxl", DSSpacing.xxxl), ("xxxxl", DSSpacing.xxxxl),
    ]

    static let radii: [(name: String, value: CGFloat)] = [
        ("s", DSRadius.s), ("m", DSRadius.m), ("l", DSRadius.l), ("xl", DSRadius.xl),
    ]

    static let diets: [(emoji: String?, title: String)] = [
        (nil, "None"), ("🥕", "Veggie"), ("🌱", "Vegan"),
        ("🐟", "Pescatarian"), ("🌾", "Gluten free"), ("🥛", "Dairy free"),
    ]

    static let days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"]

    /// "#RRGGBB" (+ alpha % when translucent) of a color resolved for an
    /// environment, so a swatch shows its dark value in dark mode. The resolved
    /// `cgColor` is gamma-encoded sRGB, so the bytes match the asset catalog.
    static func hex(_ color: Color, in environment: EnvironmentValues) -> String {
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        UIColor(cgColor: color.resolve(in: environment).cgColor).getRed(&r, green: &g, blue: &b, alpha: &a)
        let rgb = String(format: "#%02X%02X%02X", Int((r * 255).rounded()), Int((g * 255).rounded()), Int((b * 255).rounded()))
        return a < 1 ? "\(rgb) @ \(Int((a * 100).rounded()))%" : rgb
    }
}

#Preview {
    DesignSystemGallery()
}

#Preview("Dark") {
    DesignSystemGallery()
        .preferredColorScheme(.dark)
}
