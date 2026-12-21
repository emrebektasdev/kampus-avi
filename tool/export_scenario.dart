import 'dart:convert';
import 'dart:io';
import 'package:kampus_avi/content.dart';
import 'package:kampus_avi/game.dart';

/// Gösterim dosyasını uygulamadaki senaryodan üretir.
void main() {
  final scenario = campus();
  final data = {
    'scenario': scenario.root.name,
    'groups': [
      for (final group in scenario.groups)
        {
          'name': group.name,
          'tasks': [
            for (final task in group.children.cast<Task>())
              {
                'id': task.id,
                'station': task.name,
                'code': 'KA1-${task.id}',
                'prerequisites': task.needs,
                'type': task.kind.name,
                'question': task.question,
                'options': task.options,
                'answer': task.solution,
                'hints': task.hints,
                'journal': task.note,
                if (task.needs.contains('T1')) ...{
                  'walkMinutes': task.walkMinutes,
                  'difficulty': task.difficulty.name,
                },
              },
          ],
        },
    ],
  };
  File('demo/senaryo.json').writeAsStringSync(
    '${const JsonEncoder.withIndent("  ").convert(data)}\n',
    encoding: utf8,
  );
}
