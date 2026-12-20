import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_avi/game.dart';
import 'package:kampus_avi/content.dart';

void main() {
  late Run run;
  setUp(() => run = Run.fresh(campus()));
  void solve(String id, String answer) {
    run = run.scan('KA1-$id').answer(id, answer);
    expect(run.at(id).done, isTrue);
  }

  for (final first in ['T2', 'T3']) {
    test('$first önce oynanabilir, iki parça olmadan kutu açılmaz', () {
      expect(run.missing('T4'), ['T2', 'T3']);
      expect(
        () => run.answer('T1', 'Kütüphane ve Laboratuvar'),
        throwsA(isA<GameError>()),
      );
      solve('T1', 'Kütüphane ve Laboratuvar');
      final order = first == 'T2' ? ['T2', 'T3'] : ['T3', 'T2'];
      for (final id in order) {
        expect(() => run.scan('KA1-T4'), throwsA(isA<GameError>()));
        expect(() => run.answer('T4', '4725'), throwsA(isA<GameError>()));
        solve(id, id == 'T2' ? '47' : '025');
      }
      expect(run.scenario.groups.first.completed(run), 3);
      expect(run.journal['T2'], contains('47'));
      expect(run.journal['T3'], contains('25'));
      expect(() => run.scan('KA1-T5'), throwsA(isA<GameError>()));
      solve('T4', '4725');
      solve('T5', '  atlas  ');
      expect(run.finished, isTrue);
      expect(run.total, 500);
    });
  }

  test('Geçersiz ve yabancı kodlar reddedilir', () {
    for (final code in ['KA2-T1', 'KA1-T9', '?', 'KA1-T1-x']) {
      expect(() => run.scan(code), throwsA(isA<GameError>()));
    }
    expect(run.total, 0);
    expect(run.at('T1').wrong, 0);
  });

  test('Tekrar tarama ve yardım ikinci kez puan değiştirmez', () {
    expect(() => run.hint('T1', 0), throwsA(isA<GameError>()));
    run = run
        .scan('KA1-T1')
        .hint('T1', 0)
        .hint('T1', 0)
        .answer('T1', 'a')
        .answer('T1', 'b')
        .scan('KA1-T1');
    expect(run.at('T1').wrong, 2);
    expect(run.at('T1').done, isFalse);
    expect(run.total, 0);
    solve('T1', 'Kütüphane ve Laboratuvar');
    expect(run.total, 80);
    expect(
      () => run.answer('T1', 'Kütüphane ve Laboratuvar'),
      throwsA(isA<GameError>()),
    );
    expect(run.scan('KA1-T1').total, 80);
  });

  test('İki farklı ipucu düşülür ve puan sıfırda kalır', () {
    run = run.scan('KA1-T1').hint('T1', 0).hint('T1', 1);
    solve('T1', 'Kütüphane ve Laboratuvar');
    expect(run.total, 80);
    run = run.scan('KA1-T3');
    for (int i = 0; i < 22; i++) {
      run = run.answer('T3', '24');
    }
    solve('T3', '25');
    expect(run.total, 80);
    expect(run.at('T3').done, isTrue);
  });

  test('Builder yinelenen kimliği, eksik bağı ve döngüyü reddeder', () {
    Task task(String id, List<String> needs) =>
        Task(id, 'Ad', 'Soru', 'Cevap', 'Bulgu', ['Yardım'], needs: needs);
    for (final tasks in [
      [task('T1', []), task('T1', [])],
      [
        task('T1', ['T9']),
      ],
      [
        task('T1', ['T2']),
        task('T2', ['T1']),
      ],
    ]) {
      expect(
        () => (ScenarioBuilder()..group('A', tasks)).build(),
        throwsFormatException,
      );
    }
  });
}
