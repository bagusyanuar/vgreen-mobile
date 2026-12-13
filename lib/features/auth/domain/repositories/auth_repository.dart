import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';

/// Contract for authentication operations.
abstract interface class AuthRepository {
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  });

  Future<Result<AuthSession>> restoreSession();

  Future<Result<void>> logout({String? deviceToken});
}
