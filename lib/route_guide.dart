import 'game.dart';

/// Daha düşük değer, daha yüksek öncelik anlamına gelir.
abstract interface class RouteStrategy {
  int priority(Task task);
}

class ShortWalk implements RouteStrategy {
  const ShortWalk();
  @override
  int priority(Task task) => task.walkMinutes;
}

class EasyPuzzle implements RouteStrategy {
  const EasyPuzzle();
  @override
  int priority(Task task) => task.difficulty.index;
}

class RouteGuide {
  const RouteGuide(this.strategy);
  final RouteStrategy strategy;

  static Iterable<Task> candidates(Run run) =>
      run.scenario.tasks.values.where((t) {
        final state = run.state(t.id);
        return state is Ready || state is Playing;
      });

  Task? suggest(Run run) {
    Task? best;
    for (final task in candidates(run)) {
      if (best == null || strategy.priority(task) < strategy.priority(best)) {
        best = task;
      }
    }
    return best;
  }
}
