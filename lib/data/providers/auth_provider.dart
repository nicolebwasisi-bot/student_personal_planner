import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock_data.dart';
import '../models/student_user.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isSubmitting;
  final String? error;
  final StudentUser? user;

  const AuthState({
    this.isAuthenticated = false,
    this.isSubmitting = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isSubmitting,
    String? error,
    bool clearError = false,
    StudentUser? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: clearError ? null : (error ?? this.error),
      user: user ?? this.user,
    );
  }
}

/// Stands in for the real Firebase Auth flow. Anything that looks like an
/// email/password gets waved through after a short delay so the UI has
/// something real to animate around.
class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState());

  Future<bool> login({required String email, required String password}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 900));

    if (!email.contains('@') || password.length < 4) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Check your email and password and try again.',
      );
      return false;
    }

    state = state.copyWith(
      isSubmitting: false,
      isAuthenticated: true,
      user: MockData.currentUser,
    );
    return true;
  }

  Future<bool> signUp({required String name, required String email, required String password}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 900));

    if (name.trim().isEmpty || !email.contains('@') || password.length < 4) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Fill in every field with a valid password of 4+ characters.',
      );
      return false;
    }

    state = state.copyWith(
      isSubmitting: false,
      isAuthenticated: true,
      user: StudentUser(id: 'u_new', name: name.trim(), email: email.trim()),
    );
    return true;
  }

  /// The account picker already did the choosing, so this just waits on
  /// what would be the Firebase round trip and signs the picked account in.
  Future<void> signInWithGoogle() async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 700));
    state = state.copyWith(
      isSubmitting: false,
      isAuthenticated: true,
      user: MockData.currentUser,
    );
  }

  void logout() {
    state = const AuthState();
  }

  void updateProfile({required String name, required String email}) {
    final current = state.user;
    if (current == null) return;
    state = state.copyWith(user: StudentUser(id: current.id, name: name, email: email));
  }

  Future<bool> changePassword({required String currentPassword, required String newPassword}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    await Future.delayed(const Duration(milliseconds: 900));

    if (currentPassword.length < 4) {
      state = state.copyWith(isSubmitting: false, error: 'Current password looks incorrect.');
      return false;
    }

    state = state.copyWith(isSubmitting: false, clearError: true);
    return true;
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});
