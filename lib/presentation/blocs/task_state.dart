import 'package:equatable/equatable.dart';
import '../../domain/entities/task.dart';
import 'task_event.dart';

enum TaskStatus { initial, loading, success, failure }

class TaskState extends Equatable {
  final TaskStatus status;
  final List<Task> allTasks;
  final List<Task> filteredTasks;
  final TaskFilter filter;

  const TaskState({
    this.status = TaskStatus.initial,
    this.allTasks = const [],
    this.filteredTasks = const [],
    this.filter = TaskFilter.all,
  });

  TaskState copyWith({
    TaskStatus? status,
    List<Task>? allTasks,
    List<Task>? filteredTasks,
    TaskFilter? filter,
  }) {
    return TaskState(
      status: status ?? this.status,
      allTasks: allTasks ?? this.allTasks,
      filteredTasks: filteredTasks ?? this.filteredTasks,
      filter: filter ?? this.filter,
    );
  }

  @override
  List<Object> get props => [status, allTasks, filteredTasks, filter];
}
