import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/presentation/providers/auth_providers.dart';

/// Manages the active authentication session and login/logout lifecycle.
class AuthNotifier extends AsyncNotifier<AuthSession?> {
  @override
  AuthSession? build() => null;

  Future<bool> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    state = const AsyncLoading();

    final useCase = ref.read(loginUseCaseProvider);
    final result = await useCase(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );

    if (!ref.mounted) return false;

    return result.fold(
      onSuccess: (session) {
        state = AsyncData(session);
        return true;
      },
      onFailure: (failure) {
        state = AsyncError(failure, StackTrace.current);
        return false;
      },
    );
  }

  Future<void> logout() async {
    final repository = ref.read(authRepositoryProvider);
    await repository.logout();
    if (!ref.mounted) return;
    state = const AsyncData(null);
  }

  /// Clears the local session when token refresh fails and notifies listeners
  /// to redirect the user back to the login screen.
  Future<void> expireSession() async {
    await ref.read(tokenStorageProvider).clearTokens();
    if (!ref.mounted) return;
    state = const AsyncData(null);
    ref.read(sessionExpiredSignalProvider.notifier).emit();
  }
}
