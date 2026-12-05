/// Pure backend DTO for an authenticated user payload.
class AuthUserModel {
  const AuthUserModel({
    this.id,
    this.fullName,
    this.email,
    this.role,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id']?.toString(),
      fullName: (json['full_name'] ?? json['name'])?.toString(),
      email: json['email']?.toString(),
      role: json['role']?.toString(),
    );
  }

  final String? id;
  final String? fullName;
  final String? email;
  final String? role;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'role': role,
    };
  }
}

/// Pure backend DTO for the login response payload.
class AuthSessionModel {
  const AuthSessionModel({
    this.user,
    this.accessToken,
    this.refreshToken,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    return AuthSessionModel(
      user: rawUser is Map<String, dynamic>
          ? AuthUserModel.fromJson(rawUser)
          : null,
      accessToken: (json['access_token'] ?? json['accessToken'])?.toString(),
      refreshToken: (json['refresh_token'] ?? json['refreshToken'])?.toString(),
    );
  }

  final AuthUserModel? user;
  final String? accessToken;
  final String? refreshToken;

  Map<String, dynamic> toJson() {
    return {
      'user': user?.toJson(),
      'access_token': accessToken,
      'refresh_token': refreshToken,
    };
  }
}
