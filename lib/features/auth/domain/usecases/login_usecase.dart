import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/repositories/auth_repository.dart';

/// Validates credentials and signs a user in via [AuthRepository].
class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AuthSession>> call({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedEmail.isEmpty || !normalizedEmail.contains('@')) {
      return const Err(
        ValidationFailure(
          message: 'Format email tidak valid.',
          details: [
            FieldError(field: 'email', message: 'Format email tidak valid.'),
          ],
        ),
      );
    }

    if (password.length < 6) {
      return const Err(
        ValidationFailure(
          message: 'Kata sandi minimal 6 karakter.',
          details: [
            FieldError(
              field: 'password',
              message: 'Kata sandi minimal 6 karakter.',
            ),
          ],
        ),
      );
    }

    return _repository.login(
      email: normalizedEmail,
      password: password,
      rememberMe: rememberMe,
    );
  }
}
