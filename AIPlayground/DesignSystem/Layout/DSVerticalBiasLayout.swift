//
//  DSVerticalBiasLayout.swift
//  AIPlayground
//
//  Fills the space it's offered and stacks its content (top to bottom, no
//  spacing) at a vertical bias inside it — like centring, but adjustable.
//  The MealPrep screens use `DSLayout.contentVerticalBias` (two fifths down).
//  An optional margin is kept above and below the content when space is tight;
//  the layout's ideal height includes it, so `ViewThatFits` can fall back to a
//  scrolling version before the content gets cramped.
//
//      DSVerticalBiasLayout(margin: DSLayout.contentMinimumMargin) {
//          tileGrid
//      }
//

import SwiftUI

struct DSVerticalBiasLayout: Layout {
    var bias: CGFloat = DSLayout.contentVerticalBias
    var margin: CGFloat = 0

    /// Top of the content inside the available height. The bias (clamped to
    /// 0…1) decides the position; the margin is then kept above and below.
    /// Content that doesn't fit is pinned below the top margin.
    static func originY(available: CGFloat, content: CGFloat, bias: CGFloat, margin: CGFloat = 0) -> CGFloat {
        let biased = max(available - content, 0) * min(max(bias, 0), 1)
        return max(margin, min(biased, available - content - margin))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let sizes = contentSizes(width: proposal.width, subviews: subviews)
        let contentHeight = sizes.reduce(0) { $0 + $1.height }
        let contentWidth = sizes.map(\.width).max() ?? 0
        return CGSize(
            width: proposal.width ?? contentWidth,
            height: max(proposal.height ?? 0, contentHeight + 2 * margin)
        )
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let sizes = contentSizes(width: bounds.width, subviews: subviews)
        let contentHeight = sizes.reduce(0) { $0 + $1.height }
        var y = bounds.minY + Self.originY(available: bounds.height, content: contentHeight, bias: bias, margin: margin)
        for (subview, size) in zip(subviews, sizes) {
            subview.place(
                at: CGPoint(x: bounds.midX, y: y),
                anchor: .top,
                proposal: ProposedViewSize(width: bounds.width, height: size.height)
            )
            y += size.height
        }
    }

    /// Each subview at its ideal height for the given width.
    private func contentSizes(width: CGFloat?, subviews: Subviews) -> [CGSize] {
        subviews.map { $0.sizeThatFits(ProposedViewSize(width: width, height: nil)) }
    }
}

#Preview {
    DSVerticalBiasLayout {
        RoundedRectangle(cornerRadius: DSRadius.l)
            .fill(DSColor.surfaceSubtle)
            .frame(height: DSSize.tileHeight)
    }
    .padding(DSSpacing.screenHorizontal)
    .background(DSColor.backgroundCanvas)
}
