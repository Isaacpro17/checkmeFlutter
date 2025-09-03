import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:checkme/models/todo.dart';
import 'package:checkme/services/storage_service.dart';

class TodoNotifier extends StateNotifier<List<Todo>> {
  TodoNotifier() : super([]) {
    _loadTodos();
  }

  final StorageService _storage = StorageService();

  Future<void> _loadTodos() async {
    state = await _storage.loadTodos();
  }

  Future<void> _save() async => _storage.saveTodos(state);

  Future<void> addTodo(Todo todo) async {
    state = [...state, todo];
    await _save();
  }

  Future<void> toggleTodo(String id) async {
    state = [
      for (final t in state)
        if (t.id == id) t.copyWith(isCompleted: !t.isCompleted) else t,
    ];
    await _save();
  }

  Future<void> deleteTodo(String id) async {
    state = state.where((t) => t.id != id).toList();
    await _save();
  }

  Future<void> updateTodo(Todo updated) async {
    state = [for (final t in state) if (t.id == updated.id) updated else t];
    await _save();
  }

  Future<void> clearAll() async {
    state = [];
    await _storage.clearTodos();
  }
}

final todoNotifierProvider = StateNotifierProvider<TodoNotifier, List<Todo>>((ref) {
  return TodoNotifier();
});

final todoByIdProvider = Provider.family<Todo?, String>((ref, id) {
  final list = ref.watch(todoNotifierProvider);
  return list.where((t) => t.id == id).firstOrNull;
});

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}


