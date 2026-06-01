// Notion の色名（"default", "blue", "green" など）を SwiftUI の Color にマップする。
// Notion 公式の色パレットを参考に、ステータスピル用の薄背景＋濃文字の組を返す。

import SwiftUI

enum NotionColorMapping {
    /// ピル背景色（薄め）
    static func backgroundColor(for color: String) -> Color {
        switch color {
        case "gray":    return Color(red: 0.91, green: 0.91, blue: 0.89)
        case "brown":   return Color(red: 0.92, green: 0.87, blue: 0.82)
        case "orange":  return Color(red: 0.99, green: 0.88, blue: 0.77)
        case "yellow":  return Color(red: 1.00, green: 0.95, blue: 0.80)
        case "green":   return Color(red: 0.86, green: 0.94, blue: 0.84)
        case "blue":    return Color(red: 0.83, green: 0.91, blue: 0.97)
        case "purple":  return Color(red: 0.91, green: 0.85, blue: 0.97)
        case "pink":    return Color(red: 0.99, green: 0.87, blue: 0.94)
        case "red":     return Color(red: 1.00, green: 0.87, blue: 0.84)
        case "default": return Color(red: 0.94, green: 0.94, blue: 0.94)
        default:        return Color.gray.opacity(0.2)
        }
    }

    /// ピル文字色（濃いめ）
    static func foregroundColor(for color: String) -> Color {
        switch color {
        case "gray":    return Color(red: 0.49, green: 0.45, blue: 0.42)
        case "brown":   return Color(red: 0.42, green: 0.27, blue: 0.18)
        case "orange":  return Color(red: 0.84, green: 0.39, blue: 0.13)
        case "yellow":  return Color(red: 0.62, green: 0.46, blue: 0.10)
        case "green":   return Color(red: 0.13, green: 0.55, blue: 0.27)
        case "blue":    return Color(red: 0.10, green: 0.49, blue: 0.78)
        case "purple":  return Color(red: 0.41, green: 0.21, blue: 0.69)
        case "pink":    return Color(red: 0.83, green: 0.27, blue: 0.55)
        case "red":     return Color(red: 0.90, green: 0.23, blue: 0.17)
        case "default": return Color(red: 0.32, green: 0.32, blue: 0.31)
        default:        return Color.primary
        }
    }
}
