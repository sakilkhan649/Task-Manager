import '../../domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    required String id,
    required String title,
    required String description,
    required bool isCompleted,
    required TaskPriority priority,
    required DateTime date,
  }) : super(
          id: id,
          title: title,
          description: description,
          isCompleted: isCompleted,
          priority: priority,
          date: date,
        );

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      isCompleted: json['isCompleted'] == 1,
      priority: _parsePriority(json['priority']),
      date: DateTime.parse(json['date']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'priority': priority.name, // 'high', 'medium', 'low'
      'date': date.toIso8601String(),
    };
  }

  static TaskPriority _parsePriority(String priority) {
    switch (priority) {
      case 'high':
        return TaskPriority.high;
      case 'medium':
        return TaskPriority.medium;
      case 'low':
        return TaskPriority.low;
      default:
        return TaskPriority.low;
    }
  }
}
