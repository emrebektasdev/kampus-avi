import 'package:flutter_test/flutter_test.dart';
import 'package:kampus_avi/game.dart';
import 'package:kampus_avi/content.dart';
import 'package:kampus_avi/route_guide.dart';

void main() {
  const walk = RouteGuide(ShortWalk());
  const easy = RouteGuide(EasyPuzzle());
  final first = Run.fresh(campus());
  final choice = first.scan('KA1-T1').answer('T1', 'Kütüphane ve Laboratuvar');
  test('Yalnızca açık istasyonlar önerilir', () {
    expect(walk.suggest(first)?.id, 'T1');
    final next = choice.scan('KA1-T2').answer('T2', '47');
    expect(walk.suggest(next)?.id, 'T3');
    expect(easy.suggest(next)?.id, 'T3');
  });
  test('Rota tercihi öneriyi değiştirir, kilitleri ve puanı etkilemez', () {
    expect(walk.suggest(choice)?.id, 'T3');
    expect(easy.suggest(choice)?.id, 'T2');
    expect(choice.total, 100);
    expect(choice.missing('T4'), ['T2', 'T3']);
  });
  test('Eklenen strateji aynı adaylardan farklı bir görevi seçebilir', () {
    expect(const RouteGuide(LastCode()).suggest(choice)?.id, 'T3');
    final end = choice
        .scan('KA1-T3')
        .answer('T3', '25')
        .scan('KA1-T2')
        .answer('T2', '47')
        .scan('KA1-T4')
        .answer('T4', '4725')
        .scan('KA1-T5')
        .answer('T5', 'atlas');
    expect(walk.suggest(end), isNull);
  });
}

class LastCode implements RouteStrategy {
  const LastCode();
  @override
  int priority(Task task) => -int.parse(task.id.substring(1));
}
