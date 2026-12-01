import 'package:flutter_test/flutter_test.dart';
import 'package:canvas_studio/canvas_studio.dart';

void main() {
  group('McpServerConfig', () {
    const config = McpServerConfig(
      id: 'mcp_1',
      name: 'Local MCP',
      endpoint: 'ws://localhost:3001/mcp',
      authToken: 'secret',
    );

    test('default values', () {
      expect(config.id, 'mcp_1');
      expect(config.name, 'Local MCP');
      expect(config.endpoint, 'ws://localhost:3001/mcp');
      expect(config.authToken, 'secret');
      expect(config.isConnected, isFalse);
      expect(config.connectedAt, isNull);
    });

    test('copyWith updates fields', () {
      final updated = config.copyWith(
        isConnected: true,
        connectedAt: DateTime(2026, 1, 1),
      );
      expect(updated.id, config.id);
      expect(updated.isConnected, isTrue);
      expect(updated.connectedAt, DateTime(2026, 1, 1));
      // original unchanged
      expect(config.isConnected, isFalse);
    });

    test('toJson / fromJson round trip', () {
      final json = config.toJson();
      final restored = McpServerConfig.fromJson(json);
      expect(restored.id, config.id);
      expect(restored.name, config.name);
      expect(restored.endpoint, config.endpoint);
      expect(restored.authToken, config.authToken);
      expect(restored.isConnected, config.isConnected);
    });

    test('fromJson handles missing optional fields', () {
      final restored = McpServerConfig.fromJson({
        'id': 'mcp_2',
        'name': 'B',
        'endpoint': 'ws://b',
      });
      expect(restored.authToken, isNull);
      expect(restored.isConnected, isFalse);
      expect(restored.connectedAt, isNull);
    });
  });
}
