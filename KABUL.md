# Kampüs Avı 0.3.0 · Bireysel kabul kontrolleri

## Doğrulama sonucu

Flutter 3.38.6 ve Dart 3.10.7 ile statik analizde sorun bulunmadı. Altı test dosyasındaki 21 test geçti. Android paketinin sürüm kodu 3, en düşük API düzeyi 24 ve hedef API düzeyi 36.

| No | Yönergedeki kontrol | Gözlenen sonuç | Kanıt |
| --- | --- | --- | --- |
| 1 | T2 ile T3 sırası ve T4 kilidi | İki sıra da 500 puanla bitti. T4, parçalar eksikken taramayı ve doğru yanıtı reddetti. | [Oyun testi](test/game_test.dart) |
| 2 | Yanlış cevap ve hatalı kart | Yanlış yanıt etkin görevi bitirmedi. Kilitli, yabancı, bozuk ve bilinmeyen kodlar kayıtlı puanı, denemeyi ve ipuçlarını değiştirmedi. | [Kabul testi](test/acceptance_test.dart) |
| 3 | Aynı ipucunu yeniden açma | İpucu gizlenip yeniden gösterildi. Bir farklı ipucu ve iki yanlış sonrası 80 puan alındı. | [Ekran denemesi](test/acceptance_test.dart) |
| 4 | Tekrarlı ödül | Tekrar okutma puanı korudu. İkinci doğru yanıt reddedildi. Yazma hatasında yeni puan veya bildirim çıkmadı. | [Oyun](test/game_test.dart), [kayıt](test/storage_test.dart) ve [hata testi](test/acceptance_test.dart) |
| 5 | Yeniden başlatma | SQLite kapatılıp açılınca aktif görev, yanlış, ipucu, günlük ve puan geri geldi. Yeni oyun sıfır puanla başladı ve eski sonuç korundu. | [SQLite](test/storage_test.dart) ve [oyun akışı](test/start_test.dart) |
| 6 | Bozuk senaryo | Aynı kimlik, bilinmeyen önkoşul ve iki görev arasında döngü ayrı ayrı reddedildi. | [Builder testi](test/game_test.dart) |

Yedinci kontrol iki kişilik ekiplere ait. Bu proje bireysel. Bir oluşturucu (Builder), bir yapısal (Composite) ve iki davranışsal (State, Observer) desen temel gereksinimi karşılar. Repository ve MVVM bu sayıya dahil değildir.

## Uçak modunda güncelleme denemesi

Android 14 emülatöründe 0.2.0 → 0.3.0 güncellemesi, uygulama verileri silinmeden yapıldı. T1 ve T3 bitmiş, T2 açıkken 200 puan vardı. [Önce](demo/before.png) ve [sonra](demo/restored.png) aynı iki yanlış ve bir ipucu görünüyordu. [T4 hâlâ kilitliydi](demo/stage.png). İpucu gizlenip tekrar açıldı. T2 80 puan getirdi ve iki bulgu da T4’te kullanılabildi.

T4 ve T5 ile [480/500 sonucuna](demo/finish.png) ulaşıldı. Uygulama zorla kapatılıp açılınca [sonuç geri yüklendi](demo/restart.png). [Yeni senaryo seçiminden](demo/choose.png) sonra [geçmişte](demo/history.png) hem eski sonuç hem de sıfır puanlı yeni oyun görüldü.

## Sınıfta tekrar etme

1. Beş QR kartını başka bir ekranda aç. Uçak modunda **Yeni oyun → Kayıp Dosya** seç. İlk görev hazır, diğer dört görev kilitli olmalı.
2. T4’ü tara. Eksik görevleri kontrol et. T1’i bitir. Her iki rota tercihi arasında geçiş yap. İzinler ve puan değişmeden öneri değişmeli.
3. Önce T3’ü çöz. T4’ü tekrar dene. T2’de bir ipucu aç, gizle ve ücretsiz göster. İki yanlış cevap gönder.
4. Uygulamayı kapatıp aç. Devam et ile T2’ye gir. İki yanlış, bir ipucu ve toplam 200 puan görmelisin. T2’yi çöz ve kartı tekrar okut. Toplam 280 puan olmalı.
5. Günlüğü kullanarak T4 ve T5’i hatasız bitir. Sonuç 480 / 500 olmalı. Yeni oyun açıp Geçmiş sekmesinde önceki sonucu kontrol et.
6. Bir tur da T2’yi önce çözerek aynı kilit koşulunu göster. Bozuk senaryolar için `flutter test test/game_test.dart --plain-name Builder` çalıştır.

## Ek özellikler

- [Strategy](lib/route_guide.dart) yalnızca oynanabilir görevleri değerlendirir. T1 ardından kısa yürüyüş T3’ü, kolay bulmaca T2’yi önerir. [Üçüncü tercih denemesi](test/route_guide_test.dart) yeni bir kuralın kilit ve puan hesabından bağımsız eklenebildiğini gösterir. Yürüyüş süreleri kurgusaldır.
- [Arayüz testi](test/accessibility_test.dart) 320 × 680 ekranda %165 yazı ölçeğiyle rota değiştirmeyi, bozuk girişte düzeltmeyi ve yardım ekranını kontrol eder. Android 14’te 0.3.0 sürümünde [izin reddi](demo/denied030.png) ardından [elle girişle ilk görev açıldı](demo/entered.png). Yükleme ve kayıt hataları için ayrı durumlar bulunur.

## Tekrar çalıştırma

```sh
flutter pub get
flutter analyze
flutter test --concurrency=1 -r expanded
dart tool/export_scenario.dart
```

Başlangıç verileri [content.dart](lib/content.dart) dosyasındadır. Son komut yalnızca yerel bir öğretim elemanı dökümü üretir. Beş kart PDF’den bağımsız okuyucuyla çözüldü ve kodların KA1-T1 ile KA1-T5 arasındaki beş benzersiz değer olduğu doğrulandı. Önceki telefon denemesinde beş kartın da okunduğu bildirildi. 0.3.0 için fiziksel kamera denemesi bu otomatik sonuçlara dahil değildir.
