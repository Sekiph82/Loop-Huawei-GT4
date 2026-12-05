// Self-check for the pure parts of ios/DexcomShare.swift. Run (macOS CI):
//   swiftc ios/DexcomShare.swift tests/main.swift -o /tmp/g7test && /tmp/g7test
import Foundation

func check(_ ok: Bool, _ what: String) {
    if !ok { print("FAIL: \(what)"); exit(1) }
}

let sample = """
[{"WT":"Date(1733400300000)","ST":"Date(1733400300000)","DT":"Date(1733400300000+0300)","Value":182,"Trend":"FortyFiveUp"},
 {"WT":"Date(1733400000000)","ST":"Date(1733400000000)","DT":"Date(1733400000000+0300)","Value":171,"Trend":4},
 {"WT":"broken","Value":99,"Trend":"Flat"}]
""".data(using: .utf8)!

let readings = try DexcomShare.parseReadings(sample)
check(readings.count == 2, "bad row skipped")
check(readings[0].mgdl == 182 && readings[0].trend == 3, "string trend")
check(readings[1].trend == 4, "numeric trend")
check(readings[0].date == Date(timeIntervalSince1970: 1_733_400_300), "WT date")
check(DexcomShare.parseDate("Date(1733400000000+0300)") == Date(timeIntervalSince1970: 1_733_400_000), "offset ignored, WT is UTC")
check(DexcomShare.parseTrend("Nope") == 0 && DexcomShare.parseTrend(42) == 0, "unknown trend")

check(DexcomShare.classify(status: 500, body: Data(#"{"Code":"SessionIdNotFound"}"#.utf8)) == .sessionExpired, "session expired")
check(DexcomShare.classify(status: 500, body: Data(#"{"Code":"AccountPasswordInvalid"}"#.utf8)) == .badLogin, "bad password")
check(try DexcomShare.unquote(Data(#""abc-123""#.utf8)) == "abc-123", "unquote")

let now = Date(timeIntervalSince1970: 1_733_400_420)
let message = G7Message.make(for: readings, now: now)
check(message["v"] as? Int == 182 && message["tr"] as? Int == 3, "value + trend")
check(message["a"] as? Int == 120, "age seconds")
check(message["d"] as? Int == 11, "delta")
check(message["h"] as? [Int] == [171, 182], "history oldest first")

// Gap > 10 min: no delta
let gap = [readings[0], DexcomShare.Reading(date: readings[0].date.addingTimeInterval(-900), mgdl: 100, trend: 4)]
check(G7Message.make(for: gap, now: now)["d"] == nil, "no delta across gap")
check(G7Message.make(for: [], now: now)["t"] as? String == "e", "empty -> error message")

// Worst case size: 37 readings of 3 digits must stay under 1 KB
let full = (0..<37).map { DexcomShare.Reading(date: now.addingTimeInterval(Double(-300 * $0)), mgdl: 399, trend: 9) }
let bytes = try JSONSerialization.data(withJSONObject: G7Message.make(for: full, now: now)).count
check(bytes < 900, "message size \(bytes)")

print("OK: DexcomShare tests passed (message \(bytes) bytes)")
