// Notion API の GET /v1/databases/{id} レスポンスをデコードするためのモデル。
// 今回必要なのは「ステータス」プロパティの options のみなので、
// 不要なフィールドは無視する。

import Foundation

struct NotionDatabase: Decodable {
    let id: String
    let properties: [String: PropertyConfig]
}

/// プロパティの設定情報（タイプごとに必要な情報だけ保持）
enum PropertyConfig {
    case status(StatusConfig)
    case title
    case date
    case other

    struct StatusConfig: Decodable {
        let options: [NotionStatusOption]
    }
}

extension PropertyConfig: Decodable {
    private enum CodingKeys: String, CodingKey {
        case type, status
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)

        switch type {
        case "status":
            let info = try container.decode(StatusConfig.self, forKey: .status)
            self = .status(info)
        case "title":
            self = .title
        case "date":
            self = .date
        default:
            self = .other
        }
    }
}
