import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/auth_session.dart';
import 'package:vgreen_mobile/features/auth/domain/entities/user.dart';

/// Anti-Corruption Layer (ACL) mapping [AuthUserModel] to [User].
extension AuthUserMapper on AuthUserModel {
  User toEntity() {
    final resolvedEmail = (email ?? '').trim();
    final resolvedName = (fullName ?? '').trim();

    return User(
      id: (id ?? '').trim(),
      name: resolvedName.isNotEmpty
          ? resolvedName
          : (resolvedEmail.isNotEmpty
                ? resolvedEmail.split('@').first
                : 'Petugas VGreen'),
      email: resolvedEmail,
      role: (role ?? '').trim().isNotEmpty ? role!.trim() : 'surveyor',
    );
  }
}

/// Anti-Corruption Layer (ACL) mapping [AuthSessionModel] to [AuthSession].
extension AuthSessionMapper on AuthSessionModel {
  AuthSession toEntity() {
    return AuthSession(
      user: (user ?? const AuthUserModel()).toEntity(),
      accessToken: (accessToken ?? '').trim(),
      refreshToken: refreshToken?.trim().isNotEmpty == true
          ? refreshToken!.trim()
          : null,
    );
  }
}
