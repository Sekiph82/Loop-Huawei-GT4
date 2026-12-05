import Foundation
import Security
import SwiftUI

// Phone side of the "G7" watch app: when the watch app asks ({"t":"g"}), reads the latest Dexcom G7 values from
// Dexcom Share and answers with one small JSON message. Read-only: no Loop, pump or treatment data is touched.
@objc(HuaSideloadPrivateFeatures)
final class G7Features: NSObject, WatchFeatureProvider {
    @MainActor func makeFeatures() -> [WatchFeature] { [G7Feature()] }
}

@MainActor
final class G7Feature: WatchFeature, ObservableObject {
    static let watchPackage = "com.c8nyqf627w.g7saat"

    private weak var host: WatchFeatureHost?
    private var session: String?
    private var cache: (fetched: Date, readings: [DexcomShare.Reading])?
    @Published var status = ""

    var watchPackages: [String] { [Self.watchPackage] }

    func attach(to host: WatchFeatureHost) { self.host = host }

    func handle(_ message: [String: Any], from package: String) async -> Bool {
        guard message["t"] as? String == "g", let bridge = host?.bridge(for: package) else { return false }
        bridge.send(await payload())
        return true
    }

    func sections() -> AnyView { AnyView(G7Section(feature: self)) }

    // MARK: -

    func payload(now: Date = Date()) async -> [String: Any] {
        do {
            return G7Message.make(for: try await readings(now: now), now: now)
        } catch DexcomShare.Failure.badLogin {
            return G7Message.problem("Dexcom girişi hatalı")
        } catch G7Credentials.Missing.notSet {
            return G7Message.problem("iPhone'da Dexcom girişi yok")
        } catch {
            host?.log(.error, "G7: \(error)")
            return G7Message.problem("Dexcom'a ulaşılamadı")
        }
    }

    private func readings(now: Date) async throws -> [DexcomShare.Reading] {
        // A new G7 value comes every 5 min: within a minute of the last fetch the cache is as good as Dexcom
        if let cache, now.timeIntervalSince(cache.fetched) < 60 { return cache.readings }
        let credentials = try G7Credentials.load()
        for attempt in 0..<2 {
            if session == nil {
                session = try await DexcomShare.login(server: credentials.server, username: credentials.username,
                                                      password: credentials.password)
            }
            do {
                let readings = try await DexcomShare.latest(server: credentials.server, session: session!)
                cache = (now, readings)
                status = readings.first.map { "Son değer: \($0.mgdl) mg/dL, \($0.date.formatted(date: .omitted, time: .shortened))" }
                    ?? "Dexcom'da son 3 saatte değer yok"
                return readings
            } catch DexcomShare.Failure.sessionExpired where attempt == 0 {
                session = nil
            }
        }
        throw DexcomShare.Failure.sessionExpired
    }

    func test() async {
        cache = nil
        session = nil
        let result = await payload()
        if let problem = result["s"] as? String { status = problem }
    }

    func forget() {
        G7Credentials.delete()
        session = nil
        cache = nil
        status = "Silindi"
    }
}

// Dexcom account, kept in the iPhone Keychain only (this device, after first unlock so a background wake can read it)
struct G7Credentials: Codable {
    enum Missing: Error { case notSet }
    var username: String
    var password: String
    var serverName: String
    var server: DexcomShare.Server { DexcomShare.Server(rawValue: serverName) ?? .ous }

    private static let query: [String: Any] = [kSecClass as String: kSecClassGenericPassword,
                                               kSecAttrService as String: "g7saat.dexcomshare",
                                               kSecAttrAccount as String: "default"]

    static func load() throws -> G7Credentials {
        var item: CFTypeRef?
        var q = query
        q[kSecReturnData as String] = true
        guard SecItemCopyMatching(q as CFDictionary, &item) == errSecSuccess, let data = item as? Data,
              let value = try? JSONDecoder().decode(G7Credentials.self, from: data) else { throw Missing.notSet }
        return value
    }

    func save() -> Bool {
        Self.delete()
        var q = Self.query
        q[kSecValueData as String] = try? JSONEncoder().encode(self)
        q[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        return SecItemAdd(q as CFDictionary, nil) == errSecSuccess
    }

    static func delete() { SecItemDelete(query as CFDictionary) }
}

struct G7Section: View {
    @ObservedObject var feature: G7Feature
    @State private var username = (try? G7Credentials.load().username) ?? ""
    @State private var password = ""
    @State private var server = (try? G7Credentials.load().server) ?? .ous

    var body: some View {
        Section {
            TextField("Dexcom kullanıcı adı / e-posta", text: $username)
                .textInputAutocapitalization(.never).autocorrectionDisabled()
            SecureField("Dexcom şifresi", text: $password)
            Picker("Sunucu", selection: $server) {
                Text("ABD dışı (Türkiye)").tag(DexcomShare.Server.ous)
                Text("ABD").tag(DexcomShare.Server.us)
            }
            Button("Kaydet ve dene") {
                let saved = G7Credentials(username: username, password: password, serverName: server.rawValue).save()
                password = ""
                if saved { Task { await feature.test() } } else { feature.status = "Keychain'e kaydedilemedi" }
            }
            .disabled(username.isEmpty || password.isEmpty)
            Button("Dexcom girişini sil", role: .destructive) { feature.forget() }
            if !feature.status.isEmpty { Text(feature.status).font(.footnote) }
        } header: {
            Text("Dexcom G7 (salt okunur)")
        } footer: {
            Text("Dexcom G7 uygulamasında Paylaş açık ve en az bir takipçi olmalı. Şifre yalnız bu iPhone'un Keychain'inde durur. Resmi olmayan erişim: tedavi kararı için Dexcom uygulamasını kullanın.")
        }
    }
}
