import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_avi/main.dart';
import 'package:kampus_avi/game.dart';
import 'package:kampus_avi/content.dart';
import 'package:kampus_avi/storage.dart';

class MemoryGames implements Games {
  final rows = <int, Run>{};
  @override
  Future<List<Run>> load() async => rows.values.toList();
  @override
  Future<void> save(Run run) async {
    rows[run.started] = run;
  }
}

void main() {
  testWidgets('Dar ekranda senaryo, elle giriş, ilk görev, günlük ve geçmiş', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final model = GameViewModel(MemoryGames(), campus(), []);
    await tester.pumpWidget(MainApp(model: model));
    await tester.pumpAndSettle();
    expect(find.text('Kayıp Dosya'), findsOneWidget);
    Future<void> tap(String text) async {
      final target = find.text(text).last;
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap('Yeni oyun');
    expect(find.text('Senaryo seç'), findsOneWidget);
    await tap('Kayıp Dosya');
    await tap('Kod gir');
    await tester.enterText(find.byType(TextField), 'KA1-T1');
    await tap('İstasyona git');
    await tap('Kütüphane ve Laboratuvar');
    await tap('Cevabı kontrol et');
    expect(model.current!.total, 100);
    await tap('Görevlere dön');
    await tap('Günlük');
    expect(find.textContaining('Kitaplıktaki'), findsOneWidget);
    await tap('Geçmiş');
    expect(find.textContaining('100 puan'), findsWidgets);
    await tap('Görevler');
    for (final entry in {
      'T3': '25',
      'T2': '47',
      'T4': '4725',
      'T5': 'ATLAS',
    }.entries) {
      await tap('Kod gir');
      await tester.enterText(find.byType(TextField), 'KA1-${entry.key}');
      await tap('İstasyona git');
      await tester.enterText(find.byType(TextField), entry.value);
      await tap('Cevabı kontrol et');
      await tap(entry.key == 'T5' ? 'Sonuçları gör' : 'Görevlere dön');
    }
    expect(find.textContaining('500 / 500'), findsOneWidget);
    await tap('Yeni oyun');
    await tap('Kayıp Dosya');
    expect(model.current!.total, 0);
    expect(model.games.last.total, 500);
  });
}
