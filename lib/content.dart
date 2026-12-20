import 'game.dart';

Scenario campus() =>
    (ScenarioBuilder()
          ..group('İz sürme', [
            Task(
              'T1',
              'Araştırma Ofisi',
              'Masada bir not var. “İlk parçayı kitapların arasında, ikinciyi deney tüplerinin yanında bıraktım.” Hangi iki istasyona gitmelisin?',
              'Kütüphane ve Laboratuvar',
              'İki parçayı istediğin sırayla topla. Kitaplıktaki parça ilk sırada.',
              [
                'Kitapların ödünç verildiği yeri düşün.',
                'Deney tüpleri laboratuvarda kullanılır.',
              ],
              kind: AnswerKind.choice,
              options: const [
                'Öğrenci Merkezi ve Arşiv',
                'Kütüphane ve Laboratuvar',
                'Laboratuvar ve Arşiv',
              ],
            ),
            Task(
              'T2',
              'Kütüphane',
              'Katalogda üç kayıt var.\n\n32  ·  Gölge\n47  ·  Pusula\n61  ·  Kıyı\n\nYön bulmaya yarayan aletin kitap numarası kaç?',
              '47',
              'İlk parça  •  47',
              ['Kuzeyi gösteren aleti ara.', 'Pusula satırındaki sayıyı yaz.'],
              walkMinutes: 5,
              needs: ['T1'],
              kind: AnswerKind.number,
            ),
            Task(
              'T3',
              'Laboratuvar',
              'Bir kapta 12 ml sıvı var. Önce 18 ml ekleniyor, sonra 5 ml alınıyor. Kapta kaç ml sıvı kalır?',
              '25',
              'İkinci parça  •  25',
              ['Önce iki miktarı topla.', '30 ml’den alınan miktarı çıkar.'],
              walkMinutes: 2,
              difficulty: Difficulty.normal,
              needs: ['T1'],
              kind: AnswerKind.number,
            ),
          ])
          ..group('Arşive erişim', [
            Task(
              'T4',
              'Öğrenci Merkezi',
              'Kutunun üstünde bir kitap ve ardından bir deney tüpü çizili. Günlükteki iki parçayı bu sırayla yan yana yaz. Dört haneli kod nedir?',
              '4725',
              'Kutudaki talimat  •  Arşivde her satırın ilk harfini yukarıdan aşağıya oku.',
              [
                'Parçaları toplama, yan yana getir.',
                'Önce kütüphane, sonra laboratuvar.',
              ],
              needs: ['T2', 'T3'],
            ),
            Task(
              'T5',
              'Güvenli Arşiv',
              'Kutudan çıkan talimatı uygula. Arşivin anahtar sözcüğü nedir?\n\nAkşam sessizleşir.\nTaş duvarlar soğur.\nLambalar yanar.\nAy yükselir.\nSokaklar boşalır.',
              'ATLAS',
              'Araştırma dosyası bulundu. Arşiv kaydı tamamlandı.',
              [
                'Günlükteki kutu talimatına bak.',
                'İlk iki satır A ve T ile başlıyor.',
              ],
              needs: ['T4'],
            ),
          ]))
        .build();
