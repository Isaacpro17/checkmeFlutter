import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import 'package:checkme/models/user.dart';
import 'package:checkme/services/storage_service.dart';
import 'package:checkme/services/validation_service.dart';

class AuthNotifier extends StateNotifier<User?> {
  AuthNotifier() : super(null) {
    _load();
  }

  final StorageService _storage = StorageService();

  Future<void> _load() async {
    state = await _storage.loadCurrentUser();
  }

  String? validateEmail(String? v) => ValidationService.validateEmail(v);
  String? validatePassword(String? v) => ValidationService.validatePassword(v);

  Future<void> login({required String email, required String password}) async {
    final emailError = validateEmail(email);
    final passError = validatePassword(password);
    if (emailError != null || passError != null) {
      throw Exception(emailError ?? passError);
    }
    // Mock auth: simply create a user locally
    final user = User(id: const Uuid().v4(), name: email.split('@').first, email: email);
    state = user;
    await _storage.saveCurrentUser(user);
  }

  Future<void> logout() async {
    state = null;
    await _storage.saveCurrentUser(null);
  }
}

final authNotifierProvider = StateNotifierProvider<AuthNotifier, User?>((ref) {
  return AuthNotifier();
});


