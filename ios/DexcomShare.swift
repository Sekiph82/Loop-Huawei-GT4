import Foundation

// Read-only Dexcom Share client (the "follow" service the Dexcom G7 app uploads to).
// Unofficial, undocumented API: the same endpoints Nightscout's share2nightscout-bridge and LoopFollow use.
// It only READS glucose; it never writes anything to Dexcom, Loop or the pump.
enum DexcomShare {
    enum Server: String, CaseIterable, Identifiable {
        case ous = "shareous1.dexcom.com"   // outside the US (Turkey, Europe)
        case us = "share2.dexcom.com"
        var id: String { rawValue }
    }

    struct Reading: Equatable {
        let date: Date
        let mgdl: Int
        let trend: Int   // 0 none, 1 DoubleUp, 2 SingleUp, 3 FortyFiveUp, 4 Flat, 5 FortyFiveDown, 6 SingleDown, 7 DoubleDown, 8 NotComputable, 9 RateOutOfRange
    }

    enum Failure: Error, Equatable {
        case badLogin
        case sessionExpired
        case http(Int, String)
        case badData
    }

    // Public application ID of Dexcom's own Share apps, used by every open-source Share client
    static let applicationId = "d89443d2-327c-4a6f-89e5-496bbb0317db"
    static let noSession = "00000000-0000-0000-0000-000000000000"
    private static let trendNames = ["None", "DoubleUp", "SingleUp", "FortyFiveUp", "Flat", "FortyFiveDown",
                                     "SingleDown", "DoubleDown", "NotComputable", "RateOutOfRange"]

    // MARK: - Network

    static func login(server: Server, username: String, password: String) async throws -> String {
        let accountId = try unquote(await post(server, "General/AuthenticatePublisherAccount",
            ["accountName": username, "password": password, "applicationId": applicationId]))
        let session = try unquote(await post(server, "General/LoginPublisherAccountById",
            ["accountId": accountId, "password": password, "applicationId": applicationId]))
        guard session != noSession, accountId != noSession else { throw Failure.badLogin }
        return session
    }

    static func latest(server: Server, session: String, minutes: Int = 180, maxCount: Int = 37) async throws -> [Reading] {
        let path = "Publisher/ReadPublisherLatestGlucoseValues?sessionId=\(session)&minutes=\(minutes)&maxCount=\(maxCount)"
        return try parseReadings(await post(server, path, nil))
    }

    private static func post(_ server: Server, _ path: String, _ body: [String: String]?) async throws -> Data {
        var request = URLRequest(url: URL(string: "https://\(server.rawValue)/ShareWebServices/Services/\(path)")!)
        request.httpMethod = "POST"
        request.timeoutInterval = 15
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.httpBody = try JSONSerialization.data(withJSONObject: body ?? [:])
        let (data, response) = try await URLSession.shared.data(for: request)
        let status = (response as? HTTPURLResponse)?.statusCode ?? 0
        guard status == 200 else { throw classify(status: status, body: data) }
        return data
    }

    // MARK: - Parsing (pure, covered by tests/main.swift)

    static func classify(status: Int, body: Data) -> Failure {
        let text = String(decoding: body, as: UTF8.self)
        if text.contains("SessionIdNotFound") || text.contains("SessionNotValid") { return .sessionExpired }
        if text.contains("AccountPasswordInvalid") || text.contains("SSO_AuthenticatePasswordInvalid")
            || text.contains("AccountNotFound") || text.contains("SSO_AuthenticateAccountNotFound") { return .badLogin }
        return .http(status, String(text.prefix(200)))
    }

    static func unquote(_ data: Data) throws -> String {
        guard let text = try? JSONSerialization.jsonObject(with: data, options: .fragmentsAllowed) as? String,
              !text.isEmpty else { throw Failure.badData }
        return text
    }

    // [{"WT":"Date(1733400000000)","ST":"…","DT":"…","Value":123,"Trend":"Flat"}], newest first. Trend may be a number (old API).
    static func parseReadings(_ data: Data) throws -> [Reading] {
        guard let items = try? JSONSerialization.jsonObject(with: data) as? [[String: Any]] else { throw Failure.badData }
        return items.compactMap { item in
            guard let value = item["Value"] as? Int, let wt = item["WT"] as? String, let date = parseDate(wt) else { return nil }
            return Reading(date: date, mgdl: value, trend: parseTrend(item["Trend"]))
        }
        .sorted { $0.date > $1.date }
    }

    static func parseDate(_ text: String) -> Date? {
        guard let open = text.firstIndex(of: "(") else { return nil }
        let digits = text[text.index(after: open)...].prefix { $0.isNumber }
        guard let ms = Double(digits) else { return nil }
        return Date(timeIntervalSince1970: ms / 1000)
    }

    static func parseTrend(_ value: Any?) -> Int {
        if let number = value as? Int { return (0...9).contains(number) ? number : 0 }
        if let name = value as? String { return trendNames.firstIndex(of: name) ?? 0 }
        return 0
    }
}

// Message to the watch app (pure, covered by tests). Must stay well under 1 KB.
enum G7Message {
    // {"t":"g","v":123,"tr":4,"a":seconds since the reading,"d":change vs previous or absent,"h":[oldest…newest]}
    static func make(for readings: [DexcomShare.Reading], now: Date) -> [String: Any] {
        guard let newest = readings.first else { return problem("Son 3 saatte değer yok") }
        var message: [String: Any] = ["t": "g", "v": newest.mgdl, "tr": newest.trend,
                                      "a": max(0, Int(now.timeIntervalSince(newest.date)))]
        if readings.count > 1, newest.date.timeIntervalSince(readings[1].date) < 10 * 60 {
            message["d"] = newest.mgdl - readings[1].mgdl
        }
        message["h"] = readings.prefix(37).reversed().map(\.mgdl)
        return message
    }

    static func problem(_ text: String) -> [String: Any] { ["t": "e", "s": text] }
}
