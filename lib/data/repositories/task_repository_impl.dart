import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/database_helper.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final DatabaseHelper databaseHelper;

  TaskRepositoryImpl({required this.databaseHelper});

  @override
  Future<void> addTask(Task task) async {
    final taskModel = TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      isCompleted: task.isCompleted,
      priority: task.priority,
      date: task.date,
    );
    await databaseHelper.create(taskModel);
  }

  @override
  Future<void> deleteTask(String id) async {
    await databaseHelper.delete(id);
  }

  @override
  Future<List<Task>> getTasks() async {
    return await databaseHelper.readAllTasks();
  }

  @override
  Future<void> updateTask(Task task) async {
    final taskModel = TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      isCompleted: task.isCompleted,
      priority: task.priority,
      date: task.date,
    );
    await databaseHelper.update(taskModel);
  }
}
