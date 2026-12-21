# Kampüs Avı

Bir araştırma dosyası kayıp. Ofisteki notu takip et, kütüphane ve laboratuvardaki iki parçayı birleştir, arşivi aç.

Flutter ile yazılmış, çevrimdışı çalışan bir Android oyunu. Beş istasyon, tek oyuncu ve yerel SQLite kaydı var. Hesap veya konum izni gerekmiyor.

<p>
  <img src="demo/start.png" alt="Kayıp Dosya başlangıç ekranı" width="30%">
  <img src="demo/route.png" alt="Tercihe göre istasyon önerisi" width="30%">
  <img src="demo/task.png" alt="Araştırma Ofisi bulmacası" width="30%">
</p>

## Oynamak için

[İstasyon kartlarını](demo/Istasyon-Kartlari.pdf) ayrı bir ekranda aç veya yazdır. **Yeni oyun → Kayıp Dosya** seçimiyle başla. Araştırma Ofisi kartını tara. Kamera kullanamıyorsan **Kod gir** ile kartın altındaki `KA1-T1` kodunu yaz.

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

ZIP ile çalışıyorsan arşivi çıkar, `kampus_avi` klasöründe son iki komutu çalıştır. Paketteki deneme APK’sını doğrudan kurmak için bağlı Android cihazda `adb install -r KampusAvi.apk` kullan. İlk taramada Android kamera izni ister. İzin vermeden de elle kod girebilirsin.

Deneme APK’sı için `flutter build apk --debug` çalıştır. Windows’ta Türkçe karakter içeren bir dizinde shader derleme hatası alırsan PowerShell üzerinden `.\build-apk.ps1` kullan. Bu betik geçici dizinde derleme yapar ve proje köküne `KampusAvi.apk` dosyasını kopyalar.

## Giriş, puan ve kayıt

- Android’de `mobile_scanner 7.5.1` paketinin uygulamayla gelen ML Kit modeli kullanılır. `StationEntry`, yalnız QR biçimindeki algılamaların metnini alır. Elle girilen kod da aynı `GameViewModel.scan` yolundan geçer. `Scenario.station` önce biçimi, sonra KA1 senaryosunu ve görev kodunu denetler. Görev durumuna göre `Run.scan` başlatmayı kabul eder veya reddeder.
- Cevabın başındaki ve sonundaki boşluklar atılır. Seçenek bire bir eşleşir. Sayısal cevap işaretsiz ondalık tam sayıdır, tolerans sıfırdır. Başta sıfır kabul edilir. Kutu kodu metindir. Kısa yanıtlar Dart `toUpperCase()` ile karşılaştırılır. Örneğin `atlas` kabul edilir.
- Puan yalnızca doğru cevapta `max(0, 100 − 10 × farklı ipucu − 5 × yanlış cevap)` olarak yazılır. Bir kez açılmış ipucunu gizleyip ücretsiz gösterebilirsin. Günlük bulguları da ücretsizdir.
- `sqflite 2.4.2+1` ile her oturum tek satırda tutulur. Tamamlanan görevde doğru yanıt, bulgu ve puan birlikte yazılır. 0.2.0 kayıtlarında bulunmayan cevap ve bulgular o senaryonun standart değerleriyle gösterilir. Yeni oyun önceki sonuçları korur. Sadece son oturum sürdürülebilir.

## Gösterim materyali

Çalışan senaryo [lib/content.dart](lib/content.dart) içindedir. `dart tool/export_scenario.dart` tüm soruları, iki ipucunu, cevapları, önkoşulları ve kart kodlarını `demo/senaryo.json` dosyasına yazar. Öğretim elemanına ayrılan ZIP ayrıca bu dökümü, kısa cevap anahtarını ve tasarım PDF’sini içerir. [Kabul sonuçları ve sınıf denemesi](KABUL.md) altı bireysel kontrolü açıklar.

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

0.2.0’da Android 14 emülatöründe uçak modunda [kamera izni reddedildi](demo/denied.png). Elle girişle ilk görev tamamlandı. [Kolay bulmaca](demo/easy.png) seçildiğinde öneri değişti ve puan aynı kaldı. Uygulama kapatılıp açıldığında [ilerleme geri geldi](demo/resumed.png).

## Kaynaklar

Oyun kurgusu ve puanlama Prof. Dr. Doğan Aydın’ın Tasarım Desenleri dersi için hazırladığı Kampüs Avı yönergesine dayanır. Arayüz ve ikonlar [Flutter](https://flutter.dev) ile oluşturuldu. Kamera için [mobile_scanner](https://pub.dev/packages/mobile_scanner), yerel kayıt için [sqflite](https://pub.dev/packages/sqflite) ve [path](https://pub.dev/packages/path), masaüstü testleri için [sqflite_common_ffi](https://pub.dev/packages/sqflite_common_ffi) kullanıldı. Kartlar [ReportLab](https://www.reportlab.com/) ile üretildi ve [ZXing-C++](https://github.com/zxing-cpp/zxing-cpp) ile doğrulandı.

Planlama, bulmaca içeriği, arayüz, kod, testler ve dokümantasyon için OpenAI Codex desteği alındı.
