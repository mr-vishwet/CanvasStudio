import 'package:flutter/material.dart';
import 'package:canvas_studio/canvas_studio.dart';

/// Slide-in panel for AI mode: toggle AI on/off, connect MCP / AI agents,
/// send natural-language tasks to the agent, and review task history.
class AiModePanel extends StatefulWidget {
  final CanvasController controller;
  final CanvasEditorConfig config;

  const AiModePanel({
    super.key,
    required this.controller,
    required this.config,
  });

  @override
  State<AiModePanel> createState() => _AiModePanelState();
}

class _AiModePanelState extends State<AiModePanel> {
  final _taskController = TextEditingController();
  final _serverNameController = TextEditingController();
  final _serverEndpointController = TextEditingController();
  final _authTokenController = TextEditingController();
  bool _isAddingServer = false;

  @override
  void dispose() {
    _taskController.dispose();
    _serverNameController.dispose();
    _serverEndpointController.dispose();
    _authTokenController.dispose();
    super.dispose();
  }

  Future<void> _sendTask() async {
    final task = _taskController.text.trim();
    if (task.isEmpty) return;
    _taskController.clear();
    await widget.controller.runAiTask(task);
  }

  void _toggleAddServer() => setState(() => _isAddingServer = !_isAddingServer);

  Future<void> _addServer() async {
    final name = _serverNameController.text.trim();
    final endpoint = _serverEndpointController.text.trim();
    if (name.isEmpty || endpoint.isEmpty) return;
    final config = McpServerConfig(
      id: 'mcp_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      endpoint: endpoint,
      authToken: _authTokenController.text.trim().isEmpty
          ? null
          : _authTokenController.text.trim(),
    );
    widget.controller.connectMcpServer(config);
    _serverNameController.clear();
    _serverEndpointController.clear();
    _authTokenController.clear();
    setState(() => _isAddingServer = false);
  }

  Color _statusColor(AiTaskStatus status) {
    switch (status) {
      case AiTaskStatus.completed:
        return Colors.green;
      case AiTaskStatus.failed:
        return Colors.red;
      case AiTaskStatus.pending:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final aiOn = widget.controller.isAiModeEnabled;
    final agent = widget.controller.aiAgent;

    return Container(
      width: 320,
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.dividerColor, width: 0.5),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'AI Mode',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                Switch(
                  value: aiOn,
                  onChanged: (_) => widget.controller.toggleAiMode(),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // AI agent connection
                  Text('Agent', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  ListTile(
                    leading: const Icon(Icons.auto_awesome),
                    title: const Text('AI Agent / MCP'),
                    subtitle: Text(
                      agent == null
                          ? 'Not connected'
                          : 'Connected: ${agent.runtimeType}',
                    ),
                    trailing: agent == null
                        ? const Text('None', style: TextStyle(fontSize: 11))
                        : const Icon(Icons.check_circle, color: Colors.green),
                  ),
                  const SizedBox(height: 12),

                  // MCP servers
                  Text('MCP Servers', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  if (widget.controller.mcpServers.isEmpty)
                    const Text(
                      'No MCP servers connected.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  else
                    Column(
                      children: widget.controller.mcpServers.map((s) {
                        return ListTile(
                          dense: true,
                          title: Text(s.name),
                          subtitle: Text(s.endpoint),
                          trailing: Switch(
                            value: s.isConnected,
                            onChanged: (_) =>
                                s.isConnected
                                    ? widget.controller.disconnectMcpServer(s.id)
                                    : widget.controller.connectMcpServer(s),
                          ),
                        );
                      }).toList(),
                    ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    icon: Icon(_isAddingServer
                        ? Icons.close
                        : Icons.add),
                    label: Text(_isAddingServer
                        ? 'Cancel server'
                        : 'Add MCP server'),
                    onPressed: _toggleAddServer,
                  ),
                  if (_isAddingServer) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: _serverNameController,
                      decoration: const InputDecoration(
                        labelText: 'Server name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _serverEndpointController,
                      decoration: const InputDecoration(
                        labelText: 'Endpoint (ws://...)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _authTokenController,
                      decoration: const InputDecoration(
                        labelText: 'Auth token (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton(
                      onPressed: _addServer,
                      child: const Text('Connect'),
                    ),
                  ],
                  const SizedBox(height: 24),

                  // Task input
                  Text('Task', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _taskController,
                          decoration: const InputDecoration(
                            hintText: 'e.g. Remove background from selected layer',
                            border: OutlineInputBorder(),
                          ),
                          maxLines: 1,
                          onSubmitted: (_) => _sendTask(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      FilledButton.icon(
                        icon: const Icon(Icons.send, size: 18),
                        label: const Text('Send'),
                        onPressed:
                            (aiOn && agent != null) ? _sendTask : null,
                      ),
                    ],
                  ),
                  if (widget.controller.currentAiTask != null) ...[
                    const SizedBox(height: 12),
                    _buildCurrentTask(widget.controller.currentAiTask!, theme),
                  ],
                  const SizedBox(height: 24),

                  // History
                  Text('Task History', style: theme.textTheme.titleSmall),
                  const SizedBox(height: 8),
                  if (widget.controller.aiTaskHistory.isEmpty)
                    const Text(
                      'No tasks yet.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    )
                  else
                    Column(
                      children: widget.controller.aiTaskHistory.reversed.map((r) {
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            r.task,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: Chip(
                            label: Text(r.status.name.toUpperCase()),
                            labelStyle: const TextStyle(fontSize: 9),
                            backgroundColor:
                                _statusColor(r.status).withValues(
                              alpha: 0.15,
                            ),
                          ),
                          subtitle: r.error != null
                              ? Text(
                                  r.error!,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.red,
                                  ),
                                )
                              : null,
                        );
                      }).toList(),
                    ),
                  if (widget.controller.aiTaskHistory.isNotEmpty)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: widget.controller.clearAiHistory,
                        child: const Text('Clear history'),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentTask(AiTaskRecord record, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _statusColor(record.status).withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: _statusColor(record.status).withValues(alpha: 0.4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Current task',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: _statusColor(record.status),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(record.task),
          if (record.error != null) ...[
            const SizedBox(height: 6),
            Text(
              record.error!,
              style: const TextStyle(fontSize: 12, color: Colors.red),
            ),
          ],
        ],
      ),
    );
  }
}
