import 'package:vgreen_mobile/core/network/auth_interceptor.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/user.dart';

/// Anti-Corruption Layer (ACL) mapping [AuthUserModel] to [User].
extension AuthUserMapper on AuthUserModel {
  User toEntity() {
    final resolvedEmail = (email ?? '').trim();
    final resolvedName = (name ?? '').trim();
    final resolvedRoleName = (roleName ?? '').trim();
    final resolvedRoleId = (roleId ?? '').trim();

    return User(
      id: (id ?? '').trim(),
      name: resolvedName.isNotEmpty
          ? resolvedName
          : (resolvedEmail.isNotEmpty
                ? resolvedEmail.split('@').first
                : 'Petugas VGreen'),
      email: resolvedEmail,
      role: resolvedRoleName.isNotEmpty
          ? resolvedRoleName
          : (resolvedRoleId.isNotEmpty ? resolvedRoleId : 'surveyor'),
    );
  }
}

/// Anti-Corruption Layer (ACL) mapping [AuthSessionModel] to [AuthSession].
extension AuthSessionMapper on AuthSessionModel {
  AuthSession toEntity() {
    return AuthSession(
      user: (user ?? const AuthUserModel()).toEntity(),
      accessToken: (token ?? '').trim(),
      refreshToken: refreshToken?.trim().isNotEmpty == true
          ? refreshToken!.trim()
          : null,
    );
  }

  /// Maps a refreshed [AuthSessionModel] to the network [RefreshedTokens] pair.
  RefreshedTokens? toRefreshedTokens() {
    final accessToken = (token ?? '').trim();
    if (accessToken.isEmpty) return null;

    final nextRefresh = refreshToken?.trim();
    return RefreshedTokens(
      accessToken: accessToken,
      refreshToken: (nextRefresh != null && nextRefresh.isNotEmpty)
          ? nextRefresh
          : null,
    );
  }
}
