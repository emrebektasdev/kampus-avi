import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'game.dart';
import 'route_guide.dart';

abstract interface class Games {
  Future<void> save(Run run);
  Future<List<Run>> load();
}

class SqlGames implements Games {
  SqlGames._(this.db, this.scenario);
  final Database db;
  final Scenario scenario;

  static Future<SqlGames> open(
    DatabaseFactory factory,
    String path,
    Scenario scenario,
  ) async {
    final db = await factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, _) => db.execute(
          'CREATE TABLE sessions (started INTEGER PRIMARY KEY, progress TEXT NOT NULL)',
        ),
      ),
    );
    return SqlGames._(db, scenario);
  }

  Future<void> close() => db.close();

  @override
  Future<List<Run>> load() async {
    final rows = await db.query('sessions', orderBy: 'started DESC');
    return rows.map((row) {
      final data =
          jsonDecode(row['progress'] as String) as Map<String, dynamic>;
      return Run(
        scenario,
        row['started'] as int,
        data.map(
          (id, p) => MapEntry(id, Progress.fromJson(p, scenario.tasks[id]!)),
        ),
      );
    }).toList();
  }

  // Tek SQLite yazımı hem tamamlanma bilgisini hem puanı içerir.
  @override
  Future<void> save(Run run) async {
    await db.insert('sessions', {
      'started': run.started,
      'progress': jsonEncode(run.values),
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}

typedef GameObserver = void Function(Run);

class GameViewModel {
  GameViewModel(this.repo, this.scenario, List<Run> games)
    : _games = List.of(games);
  final Games repo;
  final Scenario scenario;
  final List<Run> _games;
  List<Run> get games => List.unmodifiable(_games);
  Run? get current => _games.firstOrNull;
  RouteStrategy preference = const ShortWalk();
  Task? get suggestion =>
      current == null ? null : RouteGuide(preference).suggest(current!);
  bool get hasChoice =>
      current != null && RouteGuide.candidates(current!).length > 1;
  final _listeners = <GameObserver>{};
  bool _saving = false;
  void subscribe(GameObserver listener) => _listeners.add(listener);
  void unsubscribe(GameObserver listener) => _listeners.remove(listener);

  Future<void> _commit(Run next) async {
    if (_saving) throw const GameError('Kaydetme işlemi sürüyor.');
    if (identical(next, current)) return;
    _saving = true;
    try {
      await repo.save(next);
    } catch (_) {
      throw const GameError(
        'Kayıt yapılamadı. Boş alanı kontrol et ve tekrar dene.',
      );
    } finally {
      _saving = false;
    }
    if (current?.started == next.started) {
      _games[0] = next;
    } else {
      _games.insert(0, next);
    }
    for (final listener in _listeners.toList()) {
      listener(next);
    }
  }

  Future<void> start([Scenario? selected]) =>
      _commit(Run.fresh(selected ?? scenario));
  Future<void> scan(String code) async => _commit(current!.scan(code));
  Future<void> answer(String id, String input) async =>
      _commit(current!.answer(id, input));
  Future<void> hint(String id, int index) async =>
      _commit(current!.hint(id, index));
}
