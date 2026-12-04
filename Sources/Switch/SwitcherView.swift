import SwiftUI

struct SwitcherView: View {
    @ObservedObject var model: SwitcherModel

    var body: some View {
        FlowLayout(spacing: 10, maxWidth: model.maxWidth) {
            ForEach(Array(model.items.enumerated()), id: \.element.id) { index, item in
                WindowCard(item: item,
                           thumbnail: model.thumbnails[item.id],
                           height: model.thumbHeight,
                           isSelected: index == model.selected)
                    .onTapGesture { model.onPick(index) }
            }
        }
        .padding(16)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color(white: 0.13).opacity(0.96))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .strokeBorder(Color.white.opacity(0.08), lineWidth: 1)
        )
        .fixedSize()
    }
}

struct WindowCard: View {
    let item: WindowItem
    let thumbnail: NSImage?
    let height: CGFloat
    let isSelected: Bool

    private var width: CGFloat {
        let aspect = item.size.height > 0 ? item.size.width / item.size.height : 1.6
        return min(max(height * aspect, height * 0.8), height * 2)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                if let icon = item.icon {
                    Image(nsImage: icon).resizable().frame(width: 18, height: 18)
                }
                Text(item.displayTitle)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                    .truncationMode(.tail)
            }
            .frame(width: width, alignment: .leading)

            ZStack {
                Color.black.opacity(0.35)
                if let thumbnail {
                    Image(nsImage: thumbnail)
                        .resizable()
                        .interpolation(.high)
                        .aspectRatio(contentMode: .fit)
                } else if let icon = item.icon {
                    Image(nsImage: icon).resizable().frame(width: 64, height: 64)
                }
            }
            .frame(width: width, height: height)
            .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        }
        .padding(8)
        .background(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .fill(isSelected ? Color.white.opacity(0.10) : .clear)
        )
        .overlay(
            RoundedRectangle(cornerRadius: 8, style: .continuous)
                .strokeBorder(isSelected ? Color.white : .clear, lineWidth: 3)
        )
        .contentShape(Rectangle())
    }
}

/// Wraps cards into centered rows when they don't fit in one line.
struct FlowLayout: Layout {
    var spacing: CGFloat
    var maxWidth: CGFloat

    private func rows(_ subviews: Subviews) -> [[(index: Int, size: CGSize)]] {
        var rows: [[(Int, CGSize)]] = [[]]
        var lineWidth: CGFloat = 0
        for (i, view) in subviews.enumerated() {
            let size = view.sizeThatFits(.unspecified)
            if !rows[rows.count - 1].isEmpty, lineWidth + spacing + size.width > maxWidth {
                rows.append([])
                lineWidth = 0
            }
            lineWidth += (rows[rows.count - 1].isEmpty ? 0 : spacing) + size.width
            rows[rows.count - 1].append((i, size))
        }
        return rows.map { $0.map { (index: $0.0, size: $0.1) } }
    }

    private func rowWidth(_ row: [(index: Int, size: CGSize)]) -> CGFloat {
        row.reduce(0) { $0 + $1.size.width } + spacing * CGFloat(max(0, row.count - 1))
    }

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = rows(subviews)
        let width = rows.map(rowWidth).max() ?? 0
        let height = rows.reduce(0) { $0 + ($1.map(\.size.height).max() ?? 0) }
            + spacing * CGFloat(max(0, rows.count - 1))
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var y = bounds.minY
        for row in rows(subviews) {
            var x = bounds.minX + (bounds.width - rowWidth(row)) / 2
            let rowHeight = row.map(\.size.height).max() ?? 0
            for (index, size) in row {
                subviews[index].place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
                x += size.width + spacing
            }
            y += rowHeight + spacing
        }
    }
}
