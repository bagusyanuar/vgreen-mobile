import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/core/notifications/fcm_device_registration_service.dart';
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
        unawaited(
          ref.read(fcmDeviceRegistrationServiceProvider).registerCurrentToken(),
        );
        return true;
      },
      onFailure: (failure) {
        state = AsyncError(failure, StackTrace.current);
        return false;
      },
    );
  }

  /// Restores the active session on cold start via `GET /auth/me`.
  ///
  /// Returns `true` if a valid session was hydrated or if the device is offline
  /// with stored tokens preserved; returns `false` if the server rejected the
  /// session and tokens were cleared.
  Future<bool> restoreSession() async {
    final result = await ref.read(authRepositoryProvider).restoreSession();
    if (!ref.mounted) return false;

    return result.fold(
      onSuccess: (session) {
        state = AsyncData(session);
        unawaited(
          ref.read(fcmDeviceRegistrationServiceProvider).registerCurrentToken(),
        );
        return true;
      },
      onFailure: (failure) {
        if (failure is NetworkFailure) {
          return true;
        }
        state = const AsyncData(null);
        return false;
      },
    );
  }

  Future<void> logout() async {
    await ref.read(fcmDeviceRegistrationServiceProvider).unregisterDevice();
    if (!ref.mounted) return;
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
