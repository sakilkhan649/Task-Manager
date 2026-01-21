import 'package:equatable/equatable.dart';

enum TaskPriority { high, medium, low }

class Task extends Equatable {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;
  final TaskPriority priority;
  final DateTime date;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.isCompleted,
    required this.priority,
    required this.date,
  });

  @override
  List<Object?> get props => [id, title, description, isCompleted, priority, date];
}
