import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_avi/content.dart';
import 'package:kampus_avi/game.dart';
import 'package:kampus_avi/main.dart';
import 'package:kampus_avi/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'start_test.dart' show MemoryGames;

void main() {
  sqfliteFfiInit();
  final scenario = campus();
  const pair = 'Kütüphane ve Laboratuvar';
  final opened = Run.fresh(scenario).scan('KA1-T1').answer('T1', pair);
  test('Tüm içerik, önkoşullar, gruplar ve cevap türleri', () {
    expect(scenario.groups.map((g) => g.name), ['İz sürme', 'Arşive erişim']);
    expect(scenario.root.count, 5);
    expect(
      scenario.tasks.values.map((t) => t.kind).toSet(),
      AnswerKind.values.toSet(),
    );
    final run = Run.fresh(scenario);
    for (final t in scenario.tasks.values) {
      expect(t.hints.length, inInclusiveRange(1, 2));
      expect(t.hints.toSet(), hasLength(t.hints.length));
      expect(t.accepts('  ${t.solution}   '), isTrue);
      expect(run.state(t.id), t.id == 'T1' ? isA<Ready>() : isA<Locked>());
      expect(() => run.hint(t.id, 0), throwsA(isA<GameError>()));
      expect(() => run.answer(t.id, t.solution), throwsA(isA<GameError>()));
    }
    expect(scenario.tasks['T3']!.accepts('25.01'), isFalse);
    expect(scenario.tasks['T4']!.accepts('04725'), isFalse);
    expect(opened.missing('T4'), ['T2', 'T3']);
    expect(opened.scan('KA1-T3').answer('T3', '25').missing('T4'), ['T2']);
  });

  test(
    'Gerçek günlük parçaları, doğru yanıt ve puan aynı SQLite kaydında tutulur',
    () async {
      final repo = await SqlGames.open(
        databaseFactoryFfi,
        inMemoryDatabasePath,
        scenario,
      );
      addTearDown(repo.close);
      final run = opened
          .scan('KA1-T3')
          .hint('T3', 1)
          .answer('T3', '22')
          .answer('T3', ' 025 ')
          .scan('KA1-T2')
          .answer('T2', '47');
      await repo.save(run);
      final row = (await repo.db.query('sessions')).single;
      final json = jsonDecode(row['progress'] as String);
      expect(json['T3']['points'], 85);
      expect(json['T3']['answer'], '025');
      expect(json['T3']['note'], contains('25'));
      expect(json['T2']['note'], contains('47'));
      final restored = (await repo.load()).single;
      expect(restored.journal, run.journal);
      expect(restored.total, 285);
      expect(restored.state('T4'), isA<Ready>());
    },
  );

  test('0.2.0 kayıtları yeni alanlar olmadan da açılır', () async {
    final repo = await SqlGames.open(
      databaseFactoryFfi,
      inMemoryDatabasePath,
      scenario,
    );
    addTearDown(repo.close);
    await repo.db.insert('sessions', {
      'started': 12,
      'progress': '{"T1":{"active":false,"wrong":1,"used":[0],"points":85}}',
    });
    final legacy = (await repo.load()).single;
    expect(legacy.at('T1').toJson()['answer'], pair);
    expect(legacy.journal['T1'], contains('Kitaplıktaki'));
    expect(legacy.total, 85);
    expect(legacy.at('T1').used, {0});
    expect(legacy.state('T2'), isA<Ready>());
  });

  test(
    'Hatalı kodlar ve kilitli görevler kayıtlı oturumu değiştirmez',
    () async {
      final repo = MemoryGames();
      final model = GameViewModel(repo, scenario, [opened]);
      await model.scan('KA1-T3');
      await model.hint('T3', 0);
      final before = model.current!;
      for (final code in ['KA1-T4', 'KA1-T89', 'KA9-T3', 'ABC']) {
        await expectLater(model.scan(code), throwsA(isA<GameError>()));
      }
      expect(repo.rows.values.single, same(before));
      expect(model.current!.total, 100);
      expect(model.current!.at('T3').wrong, 0);
      expect(model.current!.at('T3').used, {0});
    },
  );

  test('Kayıt hatası tamamlanma veya ikinci ödül bildirimi üretmez', () async {
    final repo = await SqlGames.open(
      databaseFactoryFfi,
      inMemoryDatabasePath,
      scenario,
    );
    final model = GameViewModel(repo, scenario, [opened.scan('KA1-T3')]);
    final observed = <int>[];
    model.subscribe((r) => observed.add(r.total));
    await repo.close();
    await expectLater(model.answer('T3', '25'), throwsA(isA<GameError>()));
    expect(model.current!.state('T3'), isA<Playing>());
    expect(model.current!.total, 100);
    expect(observed, isEmpty);
  });

  testWidgets(
    'İpucu kapatılıp ücretsiz açılabilir, iki yanlışla sonuç 80 olur',
    (tester) async {
      final game = Run.fresh(scenario).scan('KA1-T1');
      final model = GameViewModel(MemoryGames(), scenario, [game]);
      await tester.pumpWidget(MainApp(model: model));
      Future<void> hit(String value) async {
        final f = find.text(value);
        expect(f, findsOneWidget);
        await tester.ensureVisible(f);
        await tester.pumpAndSettle();
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await hit('Devam et');
      await hit('T1  ·  Araştırma Ofisi');
      await hit('İpucu 1 aç  ·  −10 puan');
      await hit('İpucu 1 · Gizle');
      expect(find.textContaining('ödünç'), findsNothing);
      await hit('İpucu 1 · Göster (ücretsiz)');
      expect(find.textContaining('ödünç'), findsOneWidget);
      await hit('Laboratuvar ve Arşiv');
      await hit('Cevabı kontrol et');
      await hit('Cevabı kontrol et');
      await hit(pair);
      await hit('Cevabı kontrol et');
      expect(model.current!.total, 80);
      expect(find.text('Doğru cevap · $pair'), findsOneWidget);
    },
  );
}
