# Kampüs Avı

Bir araştırma dosyası kayıp. Ofisteki notu takip et, kütüphane ve laboratuvardaki iki parçayı birleştir, arşivi aç.

Flutter ile yazılmış, çevrimdışı çalışan bir Android oyunu. Beş istasyon, tek oyuncu ve yerel SQLite kaydı var. Hesap veya konum izni gerekmiyor.

<p>
  <img src="demo/start.png" alt="Kayıp Dosya başlangıç ekranı" width="30%">
  <img src="demo/route.png" alt="Tercihe göre istasyon önerisi" width="30%">
  <img src="demo/task.png" alt="Araştırma Ofisi bulmacası" width="30%">
</p>

## Oynamak için

[İstasyon kartlarını](demo/Istasyon-Kartlari.pdf) ayrı bir ekranda aç veya yazdır. Yeni bir oyun başlatıp Araştırma Ofisi kartını tara. Kamera kullanamıyorsan **Kod gir** ile kartın altındaki `KA1-T1` kodunu yaz.

İlk görevden sonra iki istasyon açılır. **Kısa yürüyüş** ofisten iki dakika uzaktaki laboratuvarı, **Kolay bulmaca** kütüphaneyi önerir. Süreler hikâyenin parçasıdır. İki sırada da oyun tamamlanabilir.

Her görev 100 puan değerinde. Farklı her ipucu 10, yanlış her cevap 5 puan düşürür. Günlükteki parçaları tekrar okumak ücretsiz. İlerleme otomatik kaydedilir. Yeni bir oyun açarsan önceki puanı Geçmiş sekmesinde görebilirsin.

## Kurulum

Android 7.0 ve üzeri bir telefon veya emülatör gerekir. Denenen ortam Windows, Flutter 3.38.6, Dart 3.10.7, Android SDK 36, JDK 21 ve Gradle 8.14. İlk derleme için paketlerin indirilmesi gerekir.

```sh
git clone https://github.com/emrebektasdev/kampus-avi.git
cd kampus-avi
flutter pub get
flutter run
```

Deneme APK’sı için `flutter build apk --debug` çalıştır. Windows’ta Türkçe karakter içeren bir dizinde shader derleme hatası alırsan PowerShell üzerinden `.\build-apk.ps1` kullan. Bu betik geçici dizinde derleme yapar ve proje köküne `KampusAvi.apk` dosyasını kopyalar.

## Kodda nereden başlamalı?

| Dosya | Sorumluluk |
| --- | --- |
| [content.dart](lib/content.dart) | Bulmacalar, yanıtlar, ipuçları, görev grupları ve önkoşullar |
| [game.dart](lib/game.dart) | Builder ile doğrulama, Composite ile ilerleme, State ile görev izinleri |
| [route_guide.dart](lib/route_guide.dart) | Strategy ile yürüyüş süresi veya zorluk tercihine göre öneri |
| [storage.dart](lib/storage.dart) | SQLite Repository, GameViewModel ve kayıt sonrası Observer bildirimi |
| [screens.dart](lib/screens.dart) | MVVM görünümü, oyun akışı ve sonuçlar |
| [station_entry.dart](lib/station_entry.dart) | Kamera ve elle giriş için ortak doğrulama akışı |

## Testler

```sh
flutter analyze
flutter test -r expanded
```

Testler iki görev sırasını, geçersiz kodları, tekrar ödül verilmemesini, SQLite yeniden açılışını, alternatif önerileri ve büyütülmüş yazıyla kullanımı kapsar. [Rota testi](test/route_guide_test.dart) yeni bir tercih eklemenin örneğini de içerir.

Android 14 emülatöründe uçak modunda [kamera izni reddedildi](demo/denied.png). Elle girişle ilk görev tamamlandı. [Kolay bulmaca](demo/easy.png) seçildiğinde öneri değişti ve puan aynı kaldı. Uygulama kapatılıp açıldığında [ilerleme geri geldi](demo/resumed.png).

## Kaynaklar

Oyun kurgusu ve puanlama Prof. Dr. Doğan Aydın’ın Tasarım Desenleri dersi için hazırladığı Kampüs Avı yönergesine dayanır. Arayüz ve ikonlar [Flutter](https://flutter.dev) ile oluşturuldu. Kamera için [mobile_scanner](https://pub.dev/packages/mobile_scanner), yerel kayıt için [sqflite](https://pub.dev/packages/sqflite) ve [path](https://pub.dev/packages/path), masaüstü testleri için [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) kullanıldı. Kartlar [ReportLab](https://www.reportlab.com/) ile üretildi ve [ZXing-C++](https://github.com/zxing-cpp/zxing-cpp) ile doğrulandı.

Planlama, bulmaca içeriği, arayüz, kod, testler ve dokümantasyon için OpenAI Codex desteği alındı.
