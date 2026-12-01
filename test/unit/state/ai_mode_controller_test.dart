import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:canvas_studio/canvas_studio.dart';

class _FakeAgent extends AiAgentProvider {
  String? lastTask;
  int callCount = 0;
  bool shouldFail = false;

  @override
  Future<void> performTask(String task) async {
    lastTask = task;
    callCount++;
    if (shouldFail) throw Exception('agent boom');
  }
}

class _FakeFailedAgent extends AiAgentProvider {
  @override
  Future<void> performTask(String task) async {
    throw Exception('agent boom');
  }
}

void main() {
  group('CanvasController AI mode', () {
    CanvasController _controller() =>
        CanvasController.empty(canvasSize: ui.Size(1080, 1080));

    test('AI mode is off by default', () {
      final c = _controller();
      expect(c.isAiModeEnabled, isFalse);
    });

    test('toggleAiMode flips the flag and notifies', () {
      final c = _controller();
      var notifyCount = 0;
      c.addListener(() => notifyCount++);

      c.toggleAiMode();
      expect(c.isAiModeEnabled, isTrue);
      expect(notifyCount, 1);

      c.toggleAiMode();
      expect(c.isAiModeEnabled, isFalse);
      expect(notifyCount, 2);
    });

    test('runAiTask does nothing when AI mode is off', () async {
      final c = _controller();
      final agent = _FakeAgent();
      c.setAiAgent(agent);

      await c.runAiTask('do something');
      expect(agent.callCount, 0);
      expect(c.aiTaskHistory, isEmpty);
    });

    test('runAiTask records completed task when agent succeeds', () async {
      final c = _controller();
      final agent = _FakeAgent();
      c.setAiAgent(agent);
      c.toggleAiMode();

      await c.runAiTask('Remove background from selected layer');

      expect(agent.lastTask, 'Remove background from selected layer');
      expect(agent.callCount, 1);
      expect(c.aiTaskHistory, hasLength(1));
      expect(c.aiTaskHistory.first.status, AiTaskStatus.completed);
      expect(c.aiTaskHistory.first.task, 'Remove background from selected layer');
      expect(c.aiTaskHistory.first.error, isNull);
    });

    test('runAiTask records failed task when agent throws', () async {
      final c = _controller();
      final agent = _FakeFailedAgent();
      c.setAiAgent(agent);
      c.toggleAiMode();

      await c.runAiTask('do something');

      expect(c.aiTaskHistory, hasLength(1));
      expect(c.aiTaskHistory.first.status, AiTaskStatus.failed);
      expect(c.aiTaskHistory.first.error, contains('agent boom'));
    });

    test('runAiTask records failure when no agent is connected', () async {
      final c = _controller();
      c.toggleAiMode();

      await c.runAiTask('do something');

      expect(c.aiTaskHistory, hasLength(1));
      expect(c.aiTaskHistory.first.status, AiTaskStatus.failed);
      expect(c.aiTaskHistory.first.error, contains('No AI agent connected'));
    });

    test('currentAiTask is cleared after runAiTask completes', () async {
      final c = _controller();
      final agent = _FakeAgent();
      c.setAiAgent(agent);
      c.toggleAiMode();

      await c.runAiTask('task');
      expect(c.currentAiTask, isNull);
    });

    test('connectMcpServer adds and connects a server', () {
      final c = _controller();
      final config = McpServerConfig(
        id: 'mcp_1',
        name: 'Local MCP',
        endpoint: 'ws://localhost:3001/mcp',
      );
      c.connectMcpServer(config);

      expect(c.mcpServers, hasLength(1));
      expect(c.mcpServers.first.isConnected, isTrue);
      expect(c.mcpServers.first.connectedAt, isNotNull);
    });

    test('connectMcpServer replaces existing server with same id', () {
      final c = _controller();
      c.connectMcpServer(const McpServerConfig(
        id: 'mcp_1', name: 'A', endpoint: 'ws://a',
      ));
      c.connectMcpServer(const McpServerConfig(
        id: 'mcp_1', name: 'B', endpoint: 'ws://b',
      ));

      expect(c.mcpServers, hasLength(1));
      expect(c.mcpServers.first.name, 'B');
      expect(c.mcpServers.first.endpoint, 'ws://b');
    });

    test('disconnectMcpServer marks server disconnected', () {
      final c = _controller();
      c.connectMcpServer(const McpServerConfig(
        id: 'mcp_1', name: 'A', endpoint: 'ws://a',
      ));
      c.disconnectMcpServer('mcp_1');

      expect(c.mcpServers.first.isConnected, isFalse);
      expect(c.mcpServers.first.connectedAt, isNull);
    });

    test('disconnectMcpServer with unknown id is a no-op', () {
      final c = _controller();
      c.disconnectMcpServer('unknown');
      expect(c.mcpServers, isEmpty);
    });

    test('clearAiHistory empties history', () async {
      final c = _controller();
      final agent = _FakeAgent();
      c.setAiAgent(agent);
      c.toggleAiMode();
      await c.runAiTask('task');
      expect(c.aiTaskHistory, hasLength(1));

      c.clearAiHistory();
      expect(c.aiTaskHistory, isEmpty);
    });
  });
}
