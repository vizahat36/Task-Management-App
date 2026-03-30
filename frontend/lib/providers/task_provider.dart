import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/api_service.dart';

class TaskProvider extends ChangeNotifier {
  final ApiService api = ApiService();

  List<Task> tasks = [];
  bool isLoading = false;

  // FETCH TASKS
  Future<void> fetchTasks() async {
    isLoading = true;
    notifyListeners();

    tasks = await api.getTasks();

    isLoading = false;
    notifyListeners();
  }

  // ADD TASK
  Future<void> addTask(Task task) async {
    isLoading = true;
    notifyListeners();

    await api.createTask(task);
    await fetchTasks();
  }

  // UPDATE TASK
  Future<void> updateTask(Task task) async {
    isLoading = true;
    notifyListeners();

    await api.updateTask(task);
    await fetchTasks();
  }

  // DELETE TASK
  Future<void> deleteTask(int id) async {
    await api.deleteTask(id);
    await fetchTasks();
  }
}
