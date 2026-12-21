import 'dart:math';

class GameError implements Exception {
  const GameError(this.message);
  final String message;
}

abstract interface class Objective {
  int completed(Run run);
  int get count;
}

enum AnswerKind { choice, number, text }

enum Difficulty { easy, normal, hard }

class Task implements Objective {
  Task(
    this.id,
    this.name,
    this.question,
    this.solution,
    this.note,
    List<String> hints, {
    List<String> needs = const [],
    this.kind = AnswerKind.text,
    this.walkMinutes = 1,
    this.difficulty = Difficulty.easy,
    this.options = const [],
  }) : hints = List.unmodifiable(hints),
       needs = List.unmodifiable(needs);
  final String id, name, question, solution, note;
  final List<String> hints, needs, options;
  final AnswerKind kind;
  final int walkMinutes;
  final Difficulty difficulty;

  bool accepts(String raw) {
    final value = raw.trim();
    switch (kind) {
      case AnswerKind.number:
        return RegExp(r'^[0-9]+$').hasMatch(value) &&
            int.tryParse(value) == int.parse(solution);
      case AnswerKind.choice:
        return value == solution;
      case AnswerKind.text:
        return value.toUpperCase() == solution.toUpperCase();
    }
  }

  @override
  int completed(Run run) => run.at(id).done ? 1 : 0;
  @override
  int get count => 1;
}

class Group implements Objective {
  Group(this.name, Iterable<Objective> children)
    : children = List.unmodifiable(children);
  final String name;
  final List<Objective> children;
  @override
  int completed(Run run) => children.fold(0, (n, c) => n + c.completed(run));
  @override
  int get count => children.fold(0, (n, c) => n + c.count);
}

class Scenario {
  Scenario._(this.root, this.tasks);
  final Group root;
  final Map<String, Task> tasks;
  Iterable<Group> get groups => root.children.cast<Group>();

  Task station(String raw) {
    final code = raw.trim().toUpperCase();
    if (!RegExp(r'^KA[0-9]+-T[0-9]+$').hasMatch(code)) {
      throw const GameError('Kod biçimi geçersiz. Karttaki kodu kontrol et.');
    }
    if (!code.startsWith('KA1-')) {
      throw const GameError('Bu kart başka bir senaryoya ait.');
    }
    return tasks[code.split('-').last] ??
        (throw const GameError('Bu istasyon bulunamadı.'));
  }
}

class ScenarioBuilder {
  final _groups = <Group>[];
  void group(String title, List<Task> tasks) =>
      _groups.add(Group(title, tasks));

  Scenario build() {
    final tasks = <String, Task>{};
    for (final group in _groups) {
      for (final task in group.children.cast<Task>()) {
        if (tasks.containsKey(task.id)) {
          throw FormatException('Yinelenen görev: ${task.id}');
        }
        if (task.hints.isEmpty || task.hints.length > 2) {
          throw FormatException('İpucu sayısı: ${task.id}');
        }
        tasks[task.id] = task;
      }
    }
    final visited = <String>{}, stack = <String>{};
    void visit(String id) {
      if (visited.contains(id)) return;
      final task = tasks[id];
      if (task == null) throw FormatException('Eksik önkoşul: $id');
      if (!stack.add(id)) throw FormatException('Döngü: $id');
      task.needs.forEach(visit);
      stack.remove(id);
      visited.add(id);
    }

    tasks.keys.forEach(visit);
    return Scenario._(Group('Kayıp Dosya', _groups), Map.unmodifiable(tasks));
  }
}

// State: tarama, cevap ve ipucu izinleri ekranlardan bağımsızdır.
sealed class TaskState {
  const TaskState(this.label);
  final String label;
  Progress scan(Progress p) => p;
  Progress answer(Progress p, Task task, String input) =>
      throw GameError('$label durumunda cevap verilemez.');
  Progress hint(Progress p, int index) =>
      throw GameError('$label durumunda ipucu açılamaz.');
}

class Locked extends TaskState {
  const Locked(this.requires) : super('Kilitli');
  final List<String> requires;
  @override
  Progress scan(Progress p) =>
      throw GameError('Önce ${requires.join(" ve ")} tamamlanmalı.');
}

class Ready extends TaskState {
  const Ready() : super('Hazır');
  @override
  Progress scan(Progress p) => const Progress(active: true);
}

class Playing extends TaskState {
  const Playing() : super('Devam ediyor');
  @override
  Progress hint(Progress p, int index) => p.used.contains(index)
      ? p
      : Progress(
          active: true,
          wrong: p.wrong,
          used: Set.unmodifiable({...p.used, index}),
        );

  @override
  Progress answer(Progress p, Task task, String input) => task.accepts(input)
      ? Progress(
          answer: input.trim(),
          note: task.note,
          wrong: p.wrong,
          used: p.used,
          points: max(0, 100 - 10 * p.used.length - 5 * p.wrong),
        )
      : Progress(active: true, wrong: p.wrong + 1, used: p.used);
}

class Completed extends TaskState {
  const Completed() : super('Tamamlandı');
  @override
  Progress answer(Progress p, Task task, String input) =>
      throw const GameError('Bu görevin puanı zaten kaydedildi.');
}

class Progress {
  const Progress({
    this.active = false,
    this.wrong = 0,
    this.used = const {},
    this.points,
    this.answer,
    this.note,
  });
  final bool active;
  final int wrong;
  final Set<int> used;
  final int? points;
  final String? answer, note;
  bool get done => points != null;

  Map<String, dynamic> toJson() => {
    'active': active,
    'wrong': wrong,
    'used': used.toList(),
    'points': points,
    if (done) 'answer': answer,
    if (done) 'note': note,
  };
  // 0.2.0 kayıtlarında yalnızca puan vardı. O sürümün senaryosu değişmedi.
  factory Progress.fromJson(Map<String, dynamic> row, Task task) => Progress(
    active: row['active'],
    wrong: row['wrong'],
    used: Set<int>.unmodifiable((row['used'] as List).cast<int>()),
    points: row['points'],
    answer: row['points'] == null ? null : row['answer'] ?? task.solution,
    note: row['points'] == null ? null : row['note'] ?? task.note,
  );
}

// Bir değişiklik yeni bir oturum görüntüsü üretir. Kayıt başarısız olursa eski görüntü korunur.
class Run {
  Run(this.scenario, this.started, Map<String, Progress> values)
    : values = Map.unmodifiable(values);
  Run.fresh(Scenario scenario)
    : this(scenario, DateTime.now().microsecondsSinceEpoch, {});
  final Scenario scenario;
  final int started;
  final Map<String, Progress> values;
  Progress at(String id) => values[id] ?? const Progress();
  int get total => values.values.fold(0, (n, p) => n + (p.points ?? 0));
  bool get finished => scenario.root.completed(this) == scenario.root.count;
  Map<String, String> get journal => {
    for (final t in scenario.tasks.values)
      if (at(t.id).done) t.id: at(t.id).note!,
  };

  List<String> missing(String id) =>
      scenario.tasks[id]!.needs.where((n) => !at(n).done).toList();
  TaskState state(String id) {
    if (at(id).done) return const Completed();
    final pending = missing(id);
    if (pending.isNotEmpty) return Locked(pending);
    return at(id).active ? const Playing() : const Ready();
  }

  Run _change(String id, Progress p) =>
      identical(p, at(id)) ? this : Run(scenario, started, {...values, id: p});
  Run scan(String raw) {
    final id = scenario.station(raw).id;
    return _change(id, state(id).scan(at(id)));
  }

  Run hint(String id, int index) {
    if (index < 0 || index >= scenario.tasks[id]!.hints.length) {
      throw const GameError('İpucu bulunamadı.');
    }
    return _change(id, state(id).hint(at(id), index));
  }

  Run answer(String id, String input) =>
      _change(id, state(id).answer(at(id), scenario.tasks[id]!, input));
}
