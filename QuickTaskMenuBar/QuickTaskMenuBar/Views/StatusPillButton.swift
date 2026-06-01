// Notion 風のステータスピルボタン。
// ●（色付きドット）＋ ステータス名 を丸枠で囲んだ見た目。

import SwiftUI

struct StatusPillButton: View {
    let option: NotionStatusOption
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Circle()
                    .fill(NotionColorMapping.foregroundColor(for: option.color))
                    .frame(width: 8, height: 8)
                Text(option.name)
                    .font(.system(size: 12, weight: .medium))
                    .fixedSize(horizontal: true, vertical: false)
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(
                RoundedRectangle(cornerRadius: 6)
                    .fill(NotionColorMapping.backgroundColor(for: option.color))
                    .opacity(isSelected ? 1.0 : 0.55)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 6)
                    .stroke(
                        NotionColorMapping.foregroundColor(for: option.color),
                        lineWidth: isSelected ? 1.5 : 0
                    )
            )
            .foregroundColor(NotionColorMapping.foregroundColor(for: option.color))
        }
        .buttonStyle(.plain)
    }
}
