import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/todo_model.dart';
import 'auth_service.dart';

class TodoService extends ChangeNotifier {
  final AuthService auth;

  TodoService({required this.auth});

  List<Todo> todos = [];

  final String baseUrl =
      'https://todo-app-8f1f1-default-rtdb.asia-southeast1.firebasedatabase.app';

  // Fetch todos
  Future<void> fetchTodos() async {
    if (auth.user == null) return;

    final uid = auth.user!.uid;

    final url = Uri.parse('$baseUrl/users/$uid/todos.json');

    final response = await http.get(url);

    if (response.body == 'null') {
      todos = [];
      notifyListeners();
      return;
    }

    final data = json.decode(response.body) as Map<String, dynamic>;

    todos = data.entries.map((entry) {
      return Todo.fromJson(entry.value, entry.key);
    }).toList();

    notifyListeners();
  }

  // Add todo
  Future<void> addTodo(String title) async {
    if (auth.user == null) return;

    final uid = auth.user!.uid;

    final url = Uri.parse('$baseUrl/users/$uid/todos.json');

    await http.post(
      url,
      body: json.encode({'title': title, 'completed': false}),
    );

    await fetchTodos();
  }

  // Update todo (edit or complete)
  Future<void> updateTodo(Todo todo) async {
    if (auth.user == null) return;

    final uid = auth.user!.uid;

    final url = Uri.parse('$baseUrl/users/$uid/todos/${todo.id}.json');

    await http.patch(url, body: json.encode(todo.toJson()));

    await fetchTodos();
  }

  // Delete todo
  Future<void> deleteTodo(String id) async {
    if (auth.user == null) return;

    final uid = auth.user!.uid;

    final url = Uri.parse('$baseUrl/users/$uid/todos/$id.json');

    await http.delete(url);

    await fetchTodos();
  }
}
