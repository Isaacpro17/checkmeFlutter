import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:checkme/models/category.dart';
import 'package:checkme/services/storage_service.dart';

class CategoriesNotifier extends StateNotifier<List<Category>> {
  CategoriesNotifier() : super([]) {
    _load();
  }

  final StorageService _storage = StorageService();

  Future<void> _load() async {
    final stored = await _storage.loadCategories();
    if (stored.isNotEmpty) {
      state = stored;
      return;
    }
    state = [
      Category(id: '1', name: 'Personal', icon: Icons.person, color: Colors.blue),
      Category(id: '2', name: 'Work', icon: Icons.work, color: Colors.orange),
      Category(id: '3', name: 'School', icon: Icons.school, color: Colors.green),
      Category(id: '4', name: 'Urgent', icon: Icons.priority_high, color: Colors.red),
    ];
    await _storage.saveCategories(state);
  }

  Future<void> addCategory(Category category) async {
    state = [...state, category];
    await _storage.saveCategories(state);
  }

  Future<void> updateCategory(Category category) async {
    state = [for (final c in state) if (c.id == category.id) category else c];
    await _storage.saveCategories(state);
  }

  Future<void> deleteCategory(String id) async {
    state = state.where((c) => c.id != id).toList();
    await _storage.saveCategories(state);
  }

  Future<void> reset() async {
    state = [];
    await _storage.clearCategories();
    await _load();
  }
}

final categoriesNotifierProvider = StateNotifierProvider<CategoriesNotifier, List<Category>>((ref) {
  return CategoriesNotifier();
});

final categoryByIdProvider = Provider.family<Category?, String>((ref, id) {
  final list = ref.watch(categoriesNotifierProvider);
  return list.where((c) => c.id == id).firstOrNull;
});

extension _FirstOrNull<E> on Iterable<E> {
  E? get firstOrNull => isEmpty ? null : first;
}


