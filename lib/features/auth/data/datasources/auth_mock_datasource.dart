import 'package:vgreen_mobile/core/error/exceptions.dart';
import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';

/// Mock [AuthRemoteDataSource] for local development before backend integration.
///
/// Accepts any valid email paired with `123456` or `password123` (unless the
/// email begins with `fail`), and simulates realistic latency.
class AuthMockDataSourceImpl implements AuthRemoteDataSource {
  const AuthMockDataSourceImpl({
    this.latency = const Duration(milliseconds: 650),
  });

  final Duration latency;

  @override
  Future<AuthSessionModel> login({
    required String email,
    required String password,
  }) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(latency);
    }

    final normalizedEmail = email.trim().toLowerCase();
    final isValidPassword = password == '123456' || password == 'password123';
    final isForcedFailure = normalizedEmail.startsWith('fail');

    if (!isValidPassword || isForcedFailure) {
      throw const ApiException(
        statusCode: 401,
        code: 'INVALID_CREDENTIALS',
        message: 'Email atau kata sandi salah. Gunakan kata sandi 123456 untuk mode mock.',
      );
    }

    final displayName = normalizedEmail == 'petugas@vgreen.id'
        ? 'Petugas Lapangan VGreen'
        : _formatDisplayName(normalizedEmail);

    return AuthSessionModel(
      user: AuthUserModel(
        id: 'usr-mock-001',
        fullName: displayName,
        email: normalizedEmail,
        role: 'surveyor',
      ),
      accessToken: 'mock-access-token-vgreen-001',
      refreshToken: 'mock-refresh-token-vgreen-001',
    );
  }

  @override
  Future<RefreshedTokens?> refreshToken(String refreshToken) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    if (refreshToken.isEmpty) return null;

    return const RefreshedTokens(
      accessToken: 'mock-access-token-vgreen-refreshed',
      refreshToken: 'mock-refresh-token-vgreen-refreshed',
    );
  }

  @override
  Future<void> logout() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
  }

  String _formatDisplayName(String email) {
    final localPart = email.split('@').first;
    final segments = localPart
        .split(RegExp(r'[._-]+'))
        .where((part) => part.isNotEmpty);

    if (segments.isEmpty) return 'Petugas VGreen';

    return segments
        .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
        .join(' ');
  }
}
