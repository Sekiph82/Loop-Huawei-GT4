# Huawei Watch GT 4 – Loop yardımcı uygulaması (salt okunur)

Cihaz: Huawei Watch GT 4 46 mm (PNX-B19), HarmonyOS 5.0.0, iPhone 16 ile eşli. Geliştirme: Windows 11.
Bağımsız proje: iPhone/Apple Watch Loop kurulumuna dokunmaz. Dozlama yok, resmi olmayan insülin komutu yok.
Repo public: sağlık verisi, Nightscout URL/token, Dexcom hesabı, Huawei sertifikası ASLA commit edilmez.

Durum: ✅ bitti (gerçek cihazda doğrulandı) · 📄 araştırmayla belirlendi · ⏳ bekliyor · 👤 kullanıcı · ⛔ yapılmayacak

## Faz 0 – Araştırma
- 📄 Platform: GT 4 = Lite Wearable JS (FEASIBILITY.md)
- 📄 Veri: IOB/COB/tahmin yalnız Nightscout'ta; saatten bolus resmi yok
- 📄 Ana engel: iPhone'a eşli GT 4'e geliştirme sürümü kurma yolu belgelenmemiş (Android gerekir)
- ✅ Hedef başına fizibilite tablosu (FEASIBILITY.md)

## Faz A – Kodsuz, hemen (Pod geçişinden sonra)
- 👤 Huawei Health (iOS) → Cihaz → Bildirimler: **Dexcom G7** ve **Loop** (yeni) için aç
- 👤 Test: Dexcom'da düşük/yüksek uyarısı oluşunca (veya Loop bildirimi) saatte görünüyor mu? Sonucu yaz
- ⏳ Sonuç TEST-REPORT'a

## Faz B – Kurulum engelini test (kullanıcı kararı)
- 👤 Android telefon (tercihen Huawei) bulunabilir mi?
- ⏳ "Merhaba" Lite Wearable uygulaması: DevEco (Windows) → AGC debug imza → Android ile saate kur
- ⏳ Saati iPhone'a geri eşle → uygulama kalıyor mu? (eşleşme değişimi saati sıfırlayabilir; Apple Watch/Loop'u etkilemez)
- Engel aşılamazsa: proje burada durur; Faz A ile devam

## Faz C – Salt okunur entegrasyon (Faz B başarılıysa)
- ⏳ Nightscout kurulumu (👤 hesap/hosting) + Loop NightscoutService bağlantısı
- ⏳ Wear Engine AGC başvurusu (👤, 1-2 hafta)
- ⏳ iOS köprü uygulaması (Swift, readable token, WearEngineSDK, mevcut GitHub Actions imza hattı)
- ⏳ GT 4 JS uygulaması: glikoz/trend/grafik/tahmin/IOB/COB/döngü zamanı/override adı, Türkçe, titreşimli alarm
- ⏳ Gerçek cihaz doğrulaması

## Faz D – Tedaviyi etkileyebilecek özellikler
- ⏸️ Karbonhidrat girişi, override: yalnız güvenlik değerlendirmesi + kullanıcı onayı sonrası
- ⛔ Saatten bolus (resmi desteklenen yol yok)
