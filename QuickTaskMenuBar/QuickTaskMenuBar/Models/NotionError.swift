// アプリ内で扱う Notion 関連のエラー型。

import Foundation

enum NotionError: LocalizedError {
    case noToken
    case noDatabaseId
    case apiError(statusCode: Int, message: String)
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .noToken:
            return "Notion Token が設定されていません"
        case .noDatabaseId:
            return "Database ID が設定されていません"
        case .apiError(let code, let message):
            return "APIエラー (\(code)): \(message)"
        case .decodingFailed:
            return "レスポンスの解析に失敗しました"
        }
    }
}
