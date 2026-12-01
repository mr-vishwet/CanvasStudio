/// A single AI task performed on the canvas, kept in history so the user can
/// see what the agent did and undo it.
enum AiTaskStatus { pending, completed, failed }

class AiTaskRecord {
  final String id;
  final String task;          // natural-language instruction sent to the agent
  final AiTaskStatus status;
  final DateTime createdAt;
  final String? error;        // set when status == failed

  const AiTaskRecord({
    required this.id,
    required this.task,
    required this.status,
    required this.createdAt,
    this.error,
  });

  AiTaskRecord copyWith({
    String? id,
    String? task,
    AiTaskStatus? status,
    DateTime? createdAt,
    String? error,
  }) =>
      AiTaskRecord(
        id: id ?? this.id,
        task: task ?? this.task,
        status: status ?? this.status,
        createdAt: createdAt ?? this.createdAt,
        error: error,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'task': task,
    'status': status.name,
    'created_at': createdAt.toIso8601String(),
    'error': error,
  };

  factory AiTaskRecord.fromJson(Map<String, dynamic> json) =>
      AiTaskRecord(
        id: json['id'] as String,
        task: json['task'] as String,
        status: AiTaskStatus.values.byName(json['status'] as String),
        createdAt: DateTime.parse(json['created_at'] as String),
        error: json['error'] as String?,
      );
}
