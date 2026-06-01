// Notion REST API クライアント。
// 必要な操作だけ実装する：
//   - GET  /v1/databases/{id}  …… ステータスの選択肢取得
//   - POST /v1/pages           …… タスク登録

import Foundation

final class NotionClient {
    static let shared = NotionClient()

    private let baseURL = URL(string: "https://api.notion.com/v1")!
    private let notionVersion = "2022-06-28"

    private init() {}

    // MARK: - Database 取得

    /// データベースのスキーマを取得する。
    func fetchDatabase(id: String) async throws -> NotionDatabase {
        let token = try requireToken()
        let url = baseURL.appendingPathComponent("databases").appendingPathComponent(id)

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue(notionVersion, forHTTPHeaderField: "Notion-Version")

        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response: response, data: data)

        do {
            return try JSONDecoder().decode(NotionDatabase.self, from: data)
        } catch {
            throw NotionError.decodingFailed
        }
    }

    // MARK: - タスク作成

    /// 新規ページ（タスク）を作成する。
    ///
    /// - Parameters:
    ///   - databaseId: 親 DB の ID
    ///   - title: タスク名（タイトルプロパティ）
    ///   - dueDate: 期限（Date プロパティ）
    ///   - statusName: ステータスオプションの name（nil なら未指定）
    ///   - titlePropertyName: タイトルプロパティ名（既定: "名前"）
    ///   - datePropertyName: 日付プロパティ名（既定: "期限"）
    ///   - statusPropertyName: ステータスプロパティ名（既定: "ステータス"）
    func createTask(
        databaseId: String,
        title: String,
        dueDate: Date,
        statusName: String?,
        titlePropertyName: String = "名前",
        datePropertyName: String = "期限",
        statusPropertyName: String = "ステータス"
    ) async throws {
        let token = try requireToken()
        let url = baseURL.appendingPathComponent("pages")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        request.setValue(notionVersion, forHTTPHeaderField: "Notion-Version")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        // properties を組み立てる
        var properties: [String: Any] = [
            titlePropertyName: [
                "title": [
                    ["text": ["content": title]]
                ]
            ],
            datePropertyName: [
                "date": ["start": Self.isoDateString(from: dueDate)]
            ]
        ]
        if let statusName, !statusName.isEmpty {
            properties[statusPropertyName] = [
                "status": ["name": statusName]
            ]
        }

        let body: [String: Any] = [
            "parent": ["database_id": databaseId],
            "properties": properties
        ]
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        try validate(response: response, data: data)
    }

    // MARK: - 内部ユーティリティ

    private func requireToken() throws -> String {
        guard let token = KeychainStore.shared.getToken(), !token.isEmpty else {
            throw NotionError.noToken
        }
        return token
    }

    private func validate(response: URLResponse, data: Data) throws {
        guard let http = response as? HTTPURLResponse else {
            throw NotionError.apiError(statusCode: -1, message: "Invalid response")
        }
        if !(200..<300).contains(http.statusCode) {
            let message = Self.errorMessage(from: data)
            throw NotionError.apiError(statusCode: http.statusCode, message: message)
        }
    }

    /// Notion のエラーレスポンスから message を抽出する。失敗時は生 JSON のサマリを返す。
    private static func errorMessage(from data: Data) -> String {
        if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let message = json["message"] as? String {
            return message
        }
        return String(data: data, encoding: .utf8) ?? "Unknown error"
    }

    /// Date を Notion 期待形式（"YYYY-MM-DD"）に変換する。
    private static func isoDateString(from date: Date) -> String {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.timeZone = TimeZone.current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }
}
