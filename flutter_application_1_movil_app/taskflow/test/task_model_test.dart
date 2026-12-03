import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test('convierte completed y completa campos ausentes', () {
    final task = Task.fromJson({
      'id': 7,
      'title': 'Preparar demo',
      'completed': true,
      'userId': 1,
    });
    expect(task.id, 7);
    expect(task.isCompleted, isTrue);
    expect(task.priority, 'Sin prioridad (API)');
  });
}
