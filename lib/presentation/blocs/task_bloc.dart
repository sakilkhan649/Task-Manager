import 'package:bloc/bloc.dart';
import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository taskRepository;

  TaskBloc({required this.taskRepository}) : super(const TaskState()) {
    on<LoadTasks>(_onLoadTasks);
    on<AddTask>(_onAddTask);
    on<UpdateTask>(_onUpdateTask);
    on<DeleteTask>(_onDeleteTask);
    on<FilterTasks>(_onFilterTasks);
  }

  void _onLoadTasks(LoadTasks event, Emitter<TaskState> emit) async {
    emit(state.copyWith(status: TaskStatus.loading));
    try {
      final tasks = await taskRepository.getTasks();
      emit(state.copyWith(
        status: TaskStatus.success,
        allTasks: tasks,
        filteredTasks: _applyFilter(tasks, state.filter),
      ));
    } catch (_) {
      emit(state.copyWith(status: TaskStatus.failure));
    }
  }

  void _onAddTask(AddTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.addTask(event.task);
      add(LoadTasks());
    } catch (_) {
      emit(state.copyWith(status: TaskStatus.failure));
    }
  }

  void _onUpdateTask(UpdateTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.updateTask(event.task);
      add(LoadTasks());
    } catch (_) {
      emit(state.copyWith(status: TaskStatus.failure));
    }
  }

  void _onDeleteTask(DeleteTask event, Emitter<TaskState> emit) async {
    try {
      await taskRepository.deleteTask(event.id);
      add(LoadTasks());
    } catch (_) {
      emit(state.copyWith(status: TaskStatus.failure));
    }
  }

  void _onFilterTasks(FilterTasks event, Emitter<TaskState> emit) {
    final filtered = _applyFilter(state.allTasks, event.filter);
    emit(state.copyWith(
      filter: event.filter,
      filteredTasks: filtered,
    ));
  }

  List<Task> _applyFilter(List<Task> tasks, TaskFilter filter) {
    switch (filter) {
      case TaskFilter.completed:
        return tasks.where((t) => t.isCompleted).toList();
      case TaskFilter.pending:
        return tasks.where((t) => !t.isCompleted).toList();
      case TaskFilter.high:
        return tasks.where((t) => t.priority == TaskPriority.high).toList();
      case TaskFilter.medium:
        return tasks.where((t) => t.priority == TaskPriority.medium).toList();
      case TaskFilter.low:
        return tasks.where((t) => t.priority == TaskPriority.low).toList();
      case TaskFilter.all:
      default:
        return tasks;
    }
  }
}
