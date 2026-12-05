# FEASIBILITY – Huawei Watch GT 4 (PNX-B19, HarmonyOS 5.0.0) + iPhone 16 + Loop 3.14.14

Araştırma tarihi: 2026-12-05. Hiçbir madde gerçek GT 4'te henüz doğrulanmadı.
Güven: Y = yüksek, O = orta, D = düşük.

## Platform gerçekleri
| Konu | Bulgu | Güven | Kaynak |
|---|---|---|---|
| Uygulama tipi | GT 4 = **Lite Wearable**: JS/HML/CSS, `@system.*`, JerryScript ES5.1, küçük heap. ArkTS/HarmonyOS NEXT değil; "HarmonyOS 5.0.0" saat firmware'i bunu değiştirmiyor | Y | dev.to/harmonyos/wearable-device-types-5b9l, medium.com/huawei-developers (lite vs wearable) |
| Geliştirme aracı | DevEco Studio Windows'ta çalışır, Lite Wearable şablonu + simülatör | O | github.com/AlanLinYu/huawei-lite-watch-development |
| Gerçek saate kurulum | AGC debug sertifika + UDID'li profil + imzalı HAP → **DevEco Assistant (Android)** ile telefondan saate. Rehberlerin hepsi Android/Huawei telefonu ön koşul sayıyor | Y | github.com/mariusbalanuca/harmonyOs-litewearable-qrcode, developer.huawei.com agc-help-releasefaq |
| iPhone eşleşmesinde AppGallery | GT 4 "iPhone ile AppGallery" listesinde **yok** | O-Y | consumer.huawei.com/uk/support/content/en-gb16066729 |
| Saatten HTTPS | `system.fetch` belgelerde saat listelenmiyor; Huawei personeli "Avrupa'da desteklenmiyor" dedi; iOS Health üzerinden çalıştığına kanıt yok | D | Huawei geliştirici forumu, quickapp fetch docs |
| iOS ↔ saat mesajı | **WearEngineSDK iOS** var (1.0.0.305): `P2PClient.send` (≤1 KB), `registerReceiver`, `ping`. İki uygulama da açık olmalı. AGC başvurusu 1-2 hafta; bireysel geliştiriciye sınırlı izin | Y (SDK) / O (GT 4+iOS) | developer.huawei.com connectivity-Guides phone-send-message-ios |
| Saat yüzünde canlı veri | Theme Studio yüzleri yalnız yerleşik veri; 3. parti/ağ verisi yok | O | developer.huawei.com theme-Watchface codelab |
| Arka plan yenileme | Lite JS uygulamalarında belgelenmiş arka plan servisi yok | D-O | — |
| Titreşim / depolama | `@system.vibrator`, `@system.storage` var | Y | — |
| Mevcut açık kaynak | Huawei GT için Nightscout/Loop uygulaması **yok**. En yakın şablon: minkiapps/LiveScore-Wearable-Demo (Android + Wear Engine) | O | GitHub |

## Loop veri gerçekleri
| Veri | Nereden okunur | Not |
|---|---|---|
| Glikoz + trend | Nightscout `entries` veya Dexcom Share (resmi değil) | Share: glikoz/trend only |
| Tahmin, IOB, COB, döngü zamanı, override | **Yalnız Nightscout** `devicestatus.loop/override` | HealthKit'e yazılmaz |
| Loop uzaktan komut | Nightscout → APNs → Loop, OTP (karb/bolus) | Resmi; riskli (loopdocs) |
| Saatten bolus | **Resmi yol yok** | ⛔ |

## Hedef başına sonuç
| Hedef | Teknik durum | Karar |
|---|---|---|
| iPhone Loop ile iletişim | Doğrudan yok; Nightscout + iOS köprü uygulaması + Wear Engine gerekir | ⚠️ Kurulum engeline bağlı |
| G7 anlık glikoz | iOS köprü → Wear Engine → saat uygulaması (yalnız ikisi açıkken) | ⚠️ |
| Glikoz grafiği + trend oku | Saat uygulamasında çizilebilir (canvas) | ⚠️ |
| Glikoz tahmini | Nightscout `loop.predicted` | ⚠️ Nightscout şart |
| IOB / COB | Nightscout `devicestatus.loop` | ⚠️ Nightscout şart |
| Loop durumu | `loop.timestamp`, `failureReason` | ⚠️ Nightscout şart |
| Karbonhidrat girişi | Nightscout remote carb + OTP → tedaviyi etkiler | ⏸️ Faz 2, onay sonrası değerlendirme |
| Saatten bolus | Resmi desteklenen yol yok | ⛔ Yapılmayacak |
| Geçici hedef / override | Nightscout remote override (OTP gerekmez) → tedaviyi etkiler | ⏸️ Faz 2 |
| Glikoz bildirim/alarm | **Hemen mümkün**: Huawei Health iOS bildirim yansıtma → Dexcom G7 + Loop bildirimleri saate düşer. Kod yok | ✅ aday (cihazda doğrulanacak) |
| Türkçe arayüz | Lite JS i18n muhtemel, doğrulanmadı | ⚠️ |
| Android telefon zorunlu olmaması | HuaSideload (iOS, BLE) imzalı `.bin` kurabiliyor; GT 4'te uygulama kurulumu henüz raporlanmadı | ⚠️ Test edilecek |
| Windows'tan geliştirme | DevEco Windows'ta çalışır | ✅ (araç), ❌ (kurulum adımı Android) |

## HuaSideload incelemesi (github.com/burak4arslan/huawei-watch-sideload-ios, 2026-12-05)
Kod ve issue'lar okundu, hiçbir şey çalıştırılmadı/kurulmadı.
| Konu | Bulgu | Güven |
|---|---|---|
| Ne yapıyor | iOS uygulaması; Huawei lite wearable saatle doğrudan BLE (HiChain) eşleşir. Gadgetbridge protokolünün Swift portu. AGPL-3.0 | Y (kod) |
| Kendi saat uygulamasını kurma | İmzalı `.bin` (AGC **debug** sertifika + saatin UDID'li debug profil) → Install sekmesi. **Android gerekmez**; UDID'yi uygulama gösterir | Y (GT 3 SE'de), **GT 4'te test edilmemiş** |
| iPhone ↔ saat mesaj | `WatchAppBridge` = Wear Engine P2P (service 0x34), JSON ≤1 KB, saat tarafı `bridge.js`. Wear Engine AGC başvurusu **gerekmez** | Y (GT 3 SE), GT 4'te ? |
| Saatte internet | Yok; veri telefon uygulamasından gönderilir | Y |
| Arka plan | iOS BLE state restoration: kapanırsa saat için arka planda yeniden açılır (kullanıcı kaydırıp kapatmamalı) | O |
| GT 4 (fw 5.0.0.88) raporu | Issue #6: eşleşme + **saat yüzü** çalıştı. Koşul: "Send setup after pairing" + doğru 17 haneli Huawei hesap ID; eşleşme sırasında Huawei Health'in Bluetooth izni kapalı | Y (3. kişi raporu) |
| Riskler | Yanlış/boş hesap ID → saat **kendini sıfırlayabilir**. Huawei Health bağlantısı bozulabilir (README uyarısı). Health ile eşzamanlı çalışma belirsiz ("Disconnect (release for Huawei Health)") | Y |
| Yeni firmware | HarmonyOS 6+ farklı "Developer UDID" ister (103 hatası); GT 4 = 5.0 → muhtemelen normal UDID | O |
| Gizlilik | Eşleşme anahtarı + hesap ID Keychain'de; ana Swift dosyalarında ağ çağrısı bulunmadı (grep) | O |
| İmza | Workflow imzasız IPA üretir; bizim Team C8NYQF627W ad hoc hattıyla imzalanabilir (Sideloadly/7 gün gerekmez) | O |

**Sonuç:** Faz B'nin ana engeli (Android zorunluluğu) ve Wear Engine AGC onayı bu yolla aşılabilir görünüyor. GT 4'te uygulama kurulumu ve P2P henüz kimse tarafından raporlanmadı → gerçek cihazda test şart.

## Mimari (kullanıcı onaylı yön, 2026-12-05; Apple Watch kapsam dışı)
```
Dexcom G7 → iPhone 16 Loop ─NightscoutService─> Nightscout (cgm-remote-monitor)
   ─readable token─> iOS köprü: HuaSideload çekirdeği + kendi WatchFeature'ımız (Swift, aynı imza hattı)
   ─BLE P2P JSON (≤1 KB, bridge.js)─> GT 4 "LOOP" Lite Wearable JS uygulaması
```
Saat doğrudan Nightscout'a bağlanamaz (internet yok) → iPhone köprüsü zorunlu. Köprü yalnız okur, komut göndermez.
Referanslar: LoopKit/LoopFollow (Nightscout/Dexcom okuma, IOB/COB/tahmin gösterimi), nightscout/cgm-remote-monitor (API `entries`, `devicestatus`), OpenHarmony lite JS (`@system.*`).

## Ana engeller
1. GT 4'te kendi uygulama kurulumu + P2P doğrulanmadı (HuaSideload ile test edilecek).
2. Eşleşme hesap ID gerektiriyor; hata saat sıfırlanmasına yol açabilir.
3. Huawei Health ile aynı anda bağlı kalma belirsiz → bildirim yansıtma ile çakışabilir.
4. Nightscout kurulumu gerekir (IOB/COB/tahmin için).
