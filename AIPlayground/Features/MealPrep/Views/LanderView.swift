//
//  LanderView.swift
//  AIPlayground
//
//  Figma "01 Lander": wordmark, shopping-bag artwork ringed by food emoji,
//  and the button that starts onboarding.
//

import SwiftUI

struct LanderView: View {
    let onStart: () -> Void

    var body: some View {
        VStack(spacing: DSSpacing.none) {
            Text("MealPrep")
                .dsTextStyle(.hero)
                .foregroundStyle(DSColor.textPrimary)
                .lineLimit(1)
                .minimumScaleFactor(DSTypography.minimumScaleFactor)
                .accessibilityAddTraits(.isHeader)
                .padding(.top, DSSpacing.screenTop)

            LanderArtwork()

            Button("Create your meal plan", action: onStart)
                .buttonStyle(.dsPrimary)
                .padding(.bottom, DSSpacing.screenBottom)
        }
        .padding(.horizontal, DSSpacing.screenHorizontal)
        .background(DSColor.backgroundCanvas)
        .toolbar(.hidden, for: .navigationBar)
    }
}

/// The bag with emoji floating around it, laid out exactly as in Figma and
/// scaled down as a whole when the screen is too small. Decorative, so it is
/// hidden from VoiceOver and keeps its size at every Dynamic Type setting.
private struct LanderArtwork: View {
    /// Emoji and the offset of their centre from the bag's centre (Figma frame 1:2).
    private static let emoji: [(glyph: String, offset: CGSize)] = [
        ("🍎", CGSize(width: -105, height: -120)),
        ("🥩", CGSize(width: 61, height: -137)),
        ("🥕", CGSize(width: 139, height: -33)),
        ("🧀", CGSize(width: -148, height: 0)),
        ("🫒", CGSize(width: 131, height: 118)),
        ("🌽", CGSize(width: -100, height: 138)),
        ("🍆", CGSize(width: 21, height: 175)),
    ]
    /// Smallest box, centred on the bag, that holds the bag and every emoji.
    private static let canvas = CGSize(width: 336, height: 390)

    var body: some View {
        GeometryReader { proxy in
            let scale = min(1, proxy.size.width / Self.canvas.width, proxy.size.height / Self.canvas.height)

            DSVerticalBiasLayout {
                composition
                    .frame(width: Self.canvas.width, height: Self.canvas.height)
                    .scaleEffect(scale)
                    .frame(width: Self.canvas.width * scale, height: Self.canvas.height * scale)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .dynamicTypeSize(.large)
        .accessibilityHidden(true)
    }

    private var composition: some View {
        ZStack {
            Image(.landerBag)
                .resizable()
                .scaledToFit()
                .frame(width: DSSize.heroArtwork, height: DSSize.heroArtwork)

            ForEach(Self.emoji, id: \.glyph) { item in
                Text(item.glyph)
                    .dsTextStyle(.emojiLarge)
                    .offset(item.offset)
            }
        }
    }
}

#Preview {
    LanderView {}
}
