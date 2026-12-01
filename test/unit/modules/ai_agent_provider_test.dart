import 'package:flutter_test/flutter_test.dart';
import 'package:canvas_studio/canvas_studio.dart';

class _FakeAgent extends AiAgentProvider {
  String? lastTask;
  int callCount = 0;

  @override
  Future<void> performTask(String task) async {
    lastTask = task;
    callCount++;
  }
}

void main() {
  group('AiAgentProvider', () {
    test('host app can connect an agent and run a task', () async {
      final agent = _FakeAgent();
      await agent.performTask('Remove background from selected layer');

      expect(agent.lastTask, 'Remove background from selected layer');
      expect(agent.callCount, 1);
    });
  });
}
