import 'package:flutter_test/flutter_test.dart';
import 'package:canvas_studio/canvas_studio.dart';

void main() {
  group('AiTaskRecord', () {
    final record = AiTaskRecord(
      id: 'ai_1',
      task: 'Remove background',
      status: AiTaskStatus.completed,
      createdAt: DateTime(2026, 1, 1),
    );

    test('default error is null', () {
      expect(record.error, isNull);
    });

    test('copyWith updates fields', () {
      final failed = record.copyWith(
        status: AiTaskStatus.failed,
        error: 'boom',
      );
      expect(failed.status, AiTaskStatus.failed);
      expect(failed.error, 'boom');
      expect(record.status, AiTaskStatus.completed);
      expect(record.error, isNull);
    });

    test('toJson / fromJson round trip', () {
      final restored = AiTaskRecord.fromJson(record.toJson());
      expect(restored.id, record.id);
      expect(restored.task, record.task);
      expect(restored.status, record.status);
      expect(restored.createdAt, record.createdAt);
      expect(restored.error, record.error);
    });

    test('AiTaskStatus has all three values', () {
      expect(AiTaskStatus.values, hasLength(3));
      expect(AiTaskStatus.pending.name, 'pending');
      expect(AiTaskStatus.completed.name, 'completed');
      expect(AiTaskStatus.failed.name, 'failed');
    });
  });
}
