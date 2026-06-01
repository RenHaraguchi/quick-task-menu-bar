// Notion のステータスプロパティの選択肢（Now / Next / Future など）を表す。

import Foundation

struct NotionStatusOption: Decodable, Identifiable, Hashable {
    let id: String
    let name: String
    /// "default", "gray", "blue", "green" など Notion の色名
    let color: String
}
