/// Configuration for connecting an external MCP (Model Context Protocol)
/// server or AI agent to the canvas.
///
/// The host app owns the concrete MCP client. This model only describes the
/// connection endpoint and its current state so the SDK UI can render a
/// "Connect / Disconnect" control without knowing the transport.
class McpServerConfig {
  final String id;
  final String name;
  /// WebSocket or HTTP endpoint of the MCP server, e.g. `ws://localhost:3001/mcp`.
  final String endpoint;
  /// Optional bearer token or API key sent as `Authorization` header.
  final String? authToken;
  final bool isConnected;
  final DateTime? connectedAt;

  const McpServerConfig({
    required this.id,
    required this.name,
    required this.endpoint,
    this.authToken,
    this.isConnected = false,
    this.connectedAt,
  });

  McpServerConfig copyWith({
    String? id,
    String? name,
    String? endpoint,
    String? authToken,
    bool? isConnected,
    DateTime? connectedAt,
  }) =>
      McpServerConfig(
        id: id ?? this.id,
        name: name ?? this.name,
        endpoint: endpoint ?? this.endpoint,
        authToken: authToken ?? this.authToken,
        isConnected: isConnected ?? this.isConnected,
        connectedAt: connectedAt ?? this.connectedAt,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'endpoint': endpoint,
    'auth_token': authToken,
    'is_connected': isConnected,
    'connected_at': connectedAt?.toIso8601String(),
  };

  factory McpServerConfig.fromJson(Map<String, dynamic> json) =>
      McpServerConfig(
        id: json['id'] as String,
        name: json['name'] as String,
        endpoint: json['endpoint'] as String,
        authToken: json['auth_token'] as String?,
        isConnected: (json['is_connected'] as bool?) ?? false,
        connectedAt: json['connected_at'] != null
            ? DateTime.parse(json['connected_at'] as String)
            : null,
      );
}
