import Foundation

/// 把警示與定時讀數傳到使用者自己的 Discord 頻道 (頻道 Webhook)。網址等同密碼：不寫進日誌，也不顯示在畫面上
enum DiscordWebhook {
    private static let urlKey = "DiscordWebhookURL"
    /// 測試時換成不連網的設定
    static var makeConfiguration: () -> URLSessionConfiguration = { .ephemeral }

    /// 警示共用的連線；移除或更換網址時取消還在等網路的警示
    private static var alertSession: URLSession?

    /// 不跟隨轉址，訊息只送到 Discord
    private final class NoRedirect: NSObject, URLSessionTaskDelegate {
        func urlSession(_ session: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                        newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
            completionHandler(nil)
        }
    }

    /// 有存網址就是啟用
    static var url: URL? {
        get { UserDefaults.standard.string(forKey: urlKey).flatMap(parse) }
        set {
            if newValue != url {
                alertSession?.invalidateAndCancel()
                alertSession = nil
                UserDefaults.standard.removeObject(forKey: DeviceKeys.discordPushDates)  // 換頻道後馬上傳第一筆讀數
                UserDefaults.standard.removeObject(forKey: DeviceKeys.discordAway)
            }
            if let newValue { UserDefaults.standard.set(newValue.absoluteString, forKey: urlKey) } else { UserDefaults.standard.removeObject(forKey: urlKey) }
        }
    }

    /// 只接受 Discord 的 Webhook 網址，並重組成固定格式，避免訊息被送到其他主機
    static func parse(_ text: String) -> URL? {
        let text = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let pattern = "^https://((ptb|canary)\\.)?(discord|discordapp)\\.com/api/(v[0-9]{1,2}/)?webhooks/[0-9]{1,20}/[A-Za-z0-9_-]{1,200}/?$"
        guard text.range(of: pattern, options: .regularExpression) != nil else { return nil }
        let parts = text.split(separator: "/")
        return URL(string: "https://discord.com/api/webhooks/\(parts[parts.count - 2])/\(parts[parts.count - 1])")
    }

    static func payload(title: String, body: String, date: Date) -> [String: Any] {
        // Discord 上限 2000 字；時間用 Discord 語法，延後送達時仍看得出是何時的警示
        ["content": "\("**\(title)**\n\(body)".prefix(1000))\n<t:\(Int(date.timeIntervalSince1970)):f>",
         "allowed_mentions": ["parse": [String]()]]  // 裝置名稱含 @everyone 也不會標記任何人
    }

    /// nil 表示成功
    static func failureMessage(status: Int) -> String? {
        switch status {
        case 200..<300: return nil
        case 401, 403, 404: return "Webhook 已失效，請到 Discord 重新複製網址。"
        case 429: return "傳送太頻繁，請稍後再試。"
        default: return "Discord 沒有接受訊息 (HTTP \(status))。"
        }
    }

    /// waitForNetwork：沒有網路時最多等 1 小時再送 (警示有冷卻時間，直接放棄就會漏掉)。在主執行緒呼叫與回呼，nil 表示成功
    /// shortcut: 已連上但失敗 (429、5xx、中途斷線) 不重試，若常漏訊息再加；系統通知不受影響
    static func send(title: String, body: String, to url: URL, waitForNetwork: Bool, completion: @escaping (String?) -> Void) {
        var request = URLRequest(url: url, timeoutInterval: 10)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = try? JSONSerialization.data(withJSONObject: payload(title: title, body: body, date: Date()))

        let session = (waitForNetwork ? alertSession : nil) ?? {
            let configuration = makeConfiguration()
            configuration.waitsForConnectivity = waitForNetwork
            configuration.timeoutIntervalForResource = waitForNetwork ? 3600 : 15
            return URLSession(configuration: configuration, delegate: NoRedirect(), delegateQueue: nil)
        }()
        session.dataTask(with: request) { _, response, _ in
            let status = (response as? HTTPURLResponse)?.statusCode
            let failure = status.map(failureMessage) ?? "無法連線到 Discord，請檢查網路。"
            DispatchQueue.main.async { completion(failure) }
        }.resume()
        if waitForNetwork { alertSession = session } else { session.finishTasksAndInvalidate() }
    }
}
