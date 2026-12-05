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
| Android telefon zorunlu olmaması | Geliştirme sürümünü saate kurmak için **belgelenmiş tek yol Android**; iPhone ile kurulum raporu yok | ❌ Ana engel |
| Windows'tan geliştirme | DevEco Windows'ta çalışır | ✅ (araç), ❌ (kurulum adımı Android) |

## Mimari (engel aşılırsa)
```
Loop (iPhone) ─NightscoutService─> Nightscout ─readable token─> iOS köprü uygulaması (Swift, aynı imza hattı)
   ─WearEngineSDK P2P (≤1 KB JSON)─> GT 4 Lite Wearable JS uygulaması (canvas grafik, @system.storage, vibrator)
```
Saat tarafı internete çıkmaz; tüm veri iPhone köprüsünden gelir. Köprü yalnız okur (token `readable`), komut göndermez.

## Ana engeller
1. Self-build saat uygulamasını iPhone'a eşli GT 4'e kurmanın belgelenmiş yolu yok (DevEco Assistant Android-only).
2. Wear Engine AGC onayı (1-2 hafta), GT 4 + iOS desteği resmi olarak teyitli değil.
3. Arka plan yenileme yok → veri yalnız iPhone köprüsü ve saat uygulaması açıkken akar.
4. Nightscout kurulumu gerekir (IOB/COB/tahmin için).
