# Huawei Watch GT 4 – Loop yardımcı uygulaması (salt okunur)

Cihaz: Huawei Watch GT 4 46 mm (PNX-B19), HarmonyOS 5.0.0, iPhone 16 ile eşli. Geliştirme: Windows 11.
Bağımsız proje: iPhone/Apple Watch Loop kurulumuna dokunmaz. Dozlama yok, resmi olmayan insülin komutu yok.
Repo public: sağlık verisi, Nightscout URL/token, Dexcom hesabı, Huawei sertifikası ASLA commit edilmez.

Durum: ✅ bitti (gerçek cihazda doğrulandı) · 📄 araştırmayla belirlendi · ⏳ bekliyor · 👤 kullanıcı · ⛔ yapılmayacak

## Karar 2026-12-05
- ⛔ Huawei'de LOOP uygulaması: kullanıcı vazgeçti (Faz B-D askıda)
- 📄 G7 → GT 4 doğrudan bağlantı mümkün değil (G7 şifreli BLE, Direct to Watch yalnız Apple Watch)
- ▶️ Kullanıcı B seçeneğini seçti: **G7 Saat** (salt okunur Dexcom Share → iPhone köprü → GT 4). Ayrıntı: G7.md

## G7 Saat (B seçeneği)
Plan (kullanıcı): 2026-12-06 10:00 pod/Loop geçişi → yeni Loop Perşembe 2026-12-10 10:00'a kadar sorunsuzsa GT 4 eşleşmesi. G7 Saat Loop'tan bağımsız (yalnız Dexcom Share okur); bekleme sadece aynı anda tek değişiklik için.
- ✅ Kod: ios/DexcomShare.swift, ios/G7Feature.swift, watch-app/ (Türkçe), tests/main.swift
- ✅ CI 2026-12-05 run 47550876379: self-check OK (mesaj 190 B), ad hoc imza, Team C8NYQF627W, iPhone 16 profilde, profil bitiş 2027-12-05, özellik binary'de var. Kurulmadı/çalıştırılmadı
- ✅ Saat uygulaması derlendi (imzasız, 2026-12-05): COMPILE RESULT:SUCCESS, dinamik renk stili derlendi, unsigned.bin 155 KB. Saatte çalıştırılmadı
- ✅ İmza anahtarı + CSR üretildi (signing/, git dışı; yedek: Documents\Loop-Personal-secrets\g7-signing)
- 👤 Dexcom Paylaş açık + takipçi
- ✅ G7Saat.ipa iPhone'a kuruldu 2026-12-05 (ideviceinstaller, com.C8NYQF627W.g7saat 1.0.0; iki Loop yerinde). Açılmadı/denenmedi
- ✅ Huawei hesap ID alındı (17 hane, Documents\Loop-Personal-secrets\huawei-account-id.txt; repo dışı). Health hesabı = aynı Huawei ID (kullanıcı ekran görüntüsüyle teyit 2026-12-05)
- ✅ GT 4 eşleşmesi G7 Saat ile 2026-12-05 akşam (kullanıcı, pod geçişinden önce). UDID + farklı Geliştirici UDID alındı (AGC'ye ikisi de cihaz olarak eklenip aynı debug profile konacak). Sonra Huawei Health'e geri bağlandı ✅ (sıfırlanma yok) → Documents\Loop-Personal-secrets\gt4-udid.txt (repo dışı)
- (eski not) Eşleşme adımları: Health Bluetooth geçici kapalı, Pair, UDID kopyala
- ⏳ Huawei geliştirici hesabı (bireysel) başvurusu 2026-12-05 gönderildi, inceleme 1-2 iş günü
- ⏳ AGC (Claude, tarayıcı): debug sertifika, cihaz, uygulama `com.c8nyqf627w.g7saat`, debug profil (CSR'ı Claude üretir)
- ⏳ G7.bin derle/imzala → iPhone Dosyalar → Install
- 👤 Dexcom girişi uygulamaya (Keychain)
- ⏳ Gerçek cihaz doğrulaması: değer/yaş/ok/Türkçe karakter, Health ile birlikte çalışma, arka planda uyanma

## Faz 0 – Araştırma
- 📄 Platform: GT 4 = Lite Wearable JS (FEASIBILITY.md)
- 📄 Veri: IOB/COB/tahmin yalnız Nightscout'ta; saatten bolus resmi yok
- 📄 Ana engel: GT 4'e geliştirme sürümü kurma → HuaSideload (iOS BLE) aday çözüm, GT 4'te doğrulanmadı
- ✅ Hedef başına fizibilite tablosu (FEASIBILITY.md)

## Faz A – Kodsuz bildirim (hemen)
- 👤 iPhone Ayarlar → Bluetooth → HUAWEI WATCH GT 4 (i) → **Sistem Bildirimlerini Paylaş** açık
- 👤 iPhone Ayarlar → Bildirimler → Dexcom G7 ve Loop: İzin ver + Kilit Ekranı açık, Önizleme "Her zaman"
- 👤 Huawei Health → Cihaz → Bildirimler: ana anahtar açık (iOS'ta uygulama listesi sınırlı; liste dışı uygulamalar ANCS ile genel olarak gelir)
- 👤 Test: telefon kilitliyken Dexcom/Loop bildirimi saatte görünüyor mu? → TEST-REPORT

## Faz B – HuaSideload ile kurulum testi (kullanıcı onayı şart)
- 📄 Repo incelendi (FEASIBILITY.md › HuaSideload)
- ⏳ HuaSideload'ı fork/derle, Team C8NYQF627W ad hoc imza (mevcut GitHub Actions hattı), ayrı bundle ID
- 👤 Huawei hesap ID'sini doğrula (yanlışsa saat sıfırlanabilir) · saat ayarlarını not al
- 👤 Eşleşme: Health kapalı + Bluetooth izni geçici kapalı → Pair → UDID
- ⏳ AGC: debug sertifika + cihaz (UDID) + "Merhaba" uygulama profili
- ⏳ "Merhaba" `.bin` kur + P2P ping → GT 4'te çalışıyor mu?
- ⏳ Huawei Health'e geri ver → bildirimler/senkron hâlâ çalışıyor mu? Eşzamanlı çalışma mümkün mü?
- Engel aşılamazsa: proje durur; Faz A ile devam

## Faz C – Salt okunur entegrasyon (Faz B başarılıysa)
- ⏳ Nightscout kurulumu (👤 hesap/hosting) + Loop NightscoutService bağlantısı
- ⏳ iOS köprü: HuaSideload WatchFeature, Nightscout readable token, LoopFollow'daki okuma mantığı referans
- ⏳ GT 4 "LOOP" JS uygulaması: glikoz/trend/grafik/tahmin/IOB/COB/döngü zamanı/override adı, Türkçe, titreşimli alarm
- ⏳ Gerçek cihaz doğrulaması

## Faz D – Tedaviyi etkileyebilecek özellikler
- ⏸️ Karbonhidrat girişi, override: yalnız güvenlik değerlendirmesi + kullanıcı onayı sonrası
- ⛔ Saatten bolus (resmi desteklenen yol yok)
