import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/error/failures.dart';
import 'package:vgreen_mobile/core/error/result.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/user.dart';
import 'package:vgreen_mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:vgreen_mobile/features/auth/domain/usecases/login_usecase.dart';

class _FakeAuthRepository implements AuthRepository {
  String? capturedEmail;
  String? capturedPassword;
  bool? capturedRememberMe;

  @override
  Future<Result<AuthSession>> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    capturedEmail = email;
    capturedPassword = password;
    capturedRememberMe = rememberMe;

    return Success(
      AuthSession(
        user: User(
          id: 'usr-1',
          name: 'Petugas VGreen',
          email: email,
          role: 'surveyor',
        ),
        accessToken: 'token-123',
      ),
    );
  }

  @override
  Future<Result<AuthSession>> restoreSession() async =>
      const Err(UnauthorizedFailure(message: 'Sesi tidak ditemukan.'));

  @override
  Future<Result<void>> logout({String? deviceToken}) async =>
      const Success(null);
}

void main() {
  late _FakeAuthRepository repository;
  late LoginUseCase useCase;

  setUp(() {
    repository = _FakeAuthRepository();
    useCase = LoginUseCase(repository);
  });

  test('normalizes email and delegates to repository on valid input', () async {
    final result = await useCase(
      email: '  Petugas@VGreen.id  ',
      password: 'password123',
      rememberMe: true,
    );

    expect(result.isSuccess, isTrue);
    expect(repository.capturedEmail, 'petugas@vgreen.id');
    expect(repository.capturedPassword, 'password123');
    expect(repository.capturedRememberMe, isTrue);
  });

  test('returns ValidationFailure when email is invalid', () async {
    final result = await useCase(email: 'invalid-email', password: 'password');

    expect(result.isFailure, isTrue);
    final failure = (result as Err<AuthSession>).failure;
    expect(failure, isA<ValidationFailure>());
    expect((failure as ValidationFailure).fieldError('email'), isNotNull);
    expect(repository.capturedEmail, isNull);
  });

  test(
    'returns ValidationFailure when password is shorter than 6 chars',
    () async {
      final result = await useCase(email: 'petugas@vgreen.id', password: '123');

      expect(result.isFailure, isTrue);
      final failure = (result as Err<AuthSession>).failure;
      expect(failure, isA<ValidationFailure>());
      expect((failure as ValidationFailure).fieldError('password'), isNotNull);
      expect(repository.capturedEmail, isNull);
    },
  );
}
