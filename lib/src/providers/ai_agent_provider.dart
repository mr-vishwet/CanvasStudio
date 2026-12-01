/// Host app implements this to connect their MCP / AI agent to the canvas.
///
/// Wire [performTask] to your MCP client or AI agent. The agent implementation
/// holds a reference to the [CanvasController] so it can mutate layers (add /
/// edit / remove) directly on the canvas.
abstract class AiAgentProvider {
  /// Perform [task] (a natural-language instruction) on the canvas.
  ///
  /// Returns when the agent has finished applying its changes. Throwing
  /// surfaces an error to the UI layer.
  Future<void> performTask(String task);
}
