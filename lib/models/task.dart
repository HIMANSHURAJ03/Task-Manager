import 'package:equatable/equatable.dart';

class Task extends Equatable {
  final String id;
  final String title;
  final String description;
  final int priority;
  final DateTime dueDate;
  final bool isCompleted;
  final DateTime createdAt;
  final bool isPendingSync;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.dueDate,
    required this.isCompleted,
    required this.createdAt,
    this.isPendingSync = false,
  });

  Task copyWith({
    String? title,
    String? description,
    int? priority,
    DateTime? dueDate,
    bool? isCompleted,
    bool? isPendingSync,
  }) => Task(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    priority: priority ?? this.priority,
    dueDate: dueDate ?? this.dueDate,
    isCompleted: isCompleted ?? this.isCompleted,
    createdAt: createdAt,
    isPendingSync: isPendingSync ?? this.isPendingSync,
  );

  factory Task.fromJson(Map<String, dynamic> json) => Task(
    id: json['id'] as String,
    title: json['title'] as String? ?? '',
    description: json['description'] as String? ?? '',
    priority: (json['priority'] as num?)?.toInt() ?? 2,
    dueDate: DateTime.parse(json['dueDate'] as String),
    isCompleted: json['isCompleted'] as bool? ?? false,
    createdAt: DateTime.parse(json['createdAt'] as String),
    isPendingSync: json['isPendingSync'] as bool? ?? false,
  );

  Map<String, dynamic> toJson({bool includeSync = true}) => {
    'id': id,
    'title': title,
    'description': description,
    'priority': priority,
    'dueDate': dueDate.toIso8601String(),
    'isCompleted': isCompleted,
    'createdAt': createdAt.toIso8601String(),
    if (includeSync) 'isPendingSync': isPendingSync,
  };

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    priority,
    dueDate,
    isCompleted,
    createdAt,
    isPendingSync,
  ];
}
