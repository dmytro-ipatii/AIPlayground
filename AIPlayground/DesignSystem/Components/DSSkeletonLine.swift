//
//  DSSkeletonLine.swift
//  AIPlayground
//
//  Placeholder line (Figma "Empty") shown while content such as ingredients
//  or recipe steps is not available yet.
//

import SwiftUI

struct DSSkeletonLine: View {
    var body: some View {
        Capsule()
            .fill(DSColor.surfaceSubtle)
            .frame(maxWidth: .infinity)
            .frame(height: DSSize.skeletonLineHeight)
            .accessibilityHidden(true)
    }
}

#Preview {
    VStack(spacing: DSSpacing.rowGap) {
        ForEach(0..<4, id: \.self) { _ in
            DSSkeletonLine()
        }
    }
    .padding(DSSpacing.cardPadding)
}
