import 'package:vgreen_mobile/core/error/exceptions.dart';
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
    String? deviceName,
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
        code: 'invalid_credentials',
        message: 'Email atau kata sandi salah. Gunakan kata sandi 123456 untuk mode mock.',
      );
    }

    final displayName = normalizedEmail == 'petugas@vgreen.id'
        ? 'Petugas Lapangan VGreen'
        : _formatDisplayName(normalizedEmail);

    return AuthSessionModel(
      user: AuthUserModel(
        id: 'usr-mock-001',
        name: displayName,
        email: normalizedEmail,
        roleId: 'FIELD_VENDOR',
        roleName: 'Vendor Lapangan',
        organization: 'PT VGreen Mitra',
      ),
      token: 'mock-access-token-vgreen-001',
      tokenType: 'Bearer',
      refreshToken: 'mock-refresh-token-vgreen-001',
      expiresIn: 3600,
      refreshExpiresIn: 2592000,
    );
  }

  @override
  Future<AuthSessionModel?> refreshToken(String refreshToken) async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    if (refreshToken.isEmpty) return null;

    return const AuthSessionModel(
      token: 'mock-access-token-vgreen-refreshed',
      tokenType: 'Bearer',
      refreshToken: 'mock-refresh-token-vgreen-refreshed',
      expiresIn: 3600,
      refreshExpiresIn: 2592000,
    );
  }

  @override
  Future<AuthUserModel> getMe() async {
    if (latency > Duration.zero) {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    return const AuthUserModel(
      id: 'usr-mock-001',
      name: 'Petugas Lapangan VGreen',
      email: 'petugas@vgreen.id',
      roleId: 'FIELD_VENDOR',
      roleName: 'Vendor Lapangan',
      organization: 'PT VGreen Mitra',
    );
  }

  @override
  Future<void> logout({String? deviceToken}) async {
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
