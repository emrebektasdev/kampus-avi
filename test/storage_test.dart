import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_avi/game.dart';
import 'package:kampus_avi/content.dart';
import 'package:kampus_avi/storage.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  sqfliteFfiInit();
  test(
    'SQLite yeniden açılınca puan, günlük ve etkin görev geri gelir',
    () async {
      final tmp = await Directory.systemTemp.createTemp('kampus');
      final path = '${tmp.path}/game.db';
      final scenario = campus();
      Future<SqlGames> open() =>
          SqlGames.open(databaseFactoryFfi, path, scenario);
      var repo = await open();
      addTearDown(() async {
        await repo.close();
        await tmp.delete(recursive: true);
      });
      final run = Run.fresh(scenario)
          .scan('KA1-T1')
          .answer('T1', 'Kütüphane ve Laboratuvar')
          .scan('KA1-T2')
          .hint('T2', 1)
          .answer('T2', '11');
      await repo.save(run);
      await repo.close();
      repo = await open();
      final games = await repo.load();
      expect(games, hasLength(1));
      final restored = games.single;
      expect(restored.total, 100);
      expect(restored.journal.keys, ['T1']);
      expect(restored.at('T2').active, isTrue);
      expect(restored.at('T2').wrong, 1);
      expect(restored.at('T2').used, {1});
      await repo.save(restored.answer('T2', '47'));
      await repo.save(Run.fresh(scenario));
      expect((await repo.load()).map((s) => s.total), [0, 185]);
    },
  );

  test('Gözlemci yalnızca başarılı ve benzersiz kaydı görür', () async {
    final scenario = campus();
    final repo = await SqlGames.open(
      databaseFactoryFfi,
      inMemoryDatabasePath,
      scenario,
    );
    final model = GameViewModel(repo, scenario, []);
    final totals = <int>[];
    model.subscribe((run) => totals.add(run.total));
    await model.start();
    await model.scan('KA1-T1');
    await model.answer('T1', 'Kütüphane ve Laboratuvar');
    await model.scan('KA1-T1');
    expect(totals, [0, 0, 100]);
    await repo.close();
    await expectLater(model.scan('KA1-T2'), throwsA(isA<GameError>()));
    expect(model.current!.at('T2').active, isFalse);
    expect(totals, [0, 0, 100]);
  });
}
