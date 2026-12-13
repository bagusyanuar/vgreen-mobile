/// Pure backend DTO for an authenticated user payload.
class AuthUserModel {
  const AuthUserModel({
    this.id,
    this.name,
    this.email,
    this.roleId,
    this.roleName,
    this.organization,
    this.phoneNumber,
  });

  factory AuthUserModel.fromJson(Map<String, dynamic> json) {
    return AuthUserModel(
      id: json['id']?.toString(),
      name: (json['name'] ?? json['full_name'])?.toString(),
      email: json['email']?.toString(),
      roleId: (json['role_id'] ?? json['role'])?.toString(),
      roleName: json['role_name']?.toString(),
      organization: json['organization']?.toString(),
      phoneNumber: json['phone_number']?.toString(),
    );
  }

  final String? id;
  final String? name;
  final String? email;
  final String? roleId;
  final String? roleName;
  final String? organization;
  final String? phoneNumber;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role_id': roleId,
      'role_name': roleName,
      'organization': organization,
      'phone_number': phoneNumber,
    };
  }
}

/// Pure backend DTO for the login and refresh response payload.
class AuthSessionModel {
  const AuthSessionModel({
    this.user,
    this.token,
    this.tokenType,
    this.refreshToken,
    this.expiresIn,
    this.refreshExpiresIn,
  });

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    final rawUser = json['user'];
    return AuthSessionModel(
      user: rawUser is Map<String, dynamic>
          ? AuthUserModel.fromJson(rawUser)
          : (rawUser is Map
                ? AuthUserModel.fromJson(Map<String, dynamic>.from(rawUser))
                : null),
      token: (json['token'] ?? json['access_token'] ?? json['accessToken'])
          ?.toString(),
      tokenType: json['token_type']?.toString(),
      refreshToken: (json['refresh_token'] ?? json['refreshToken'])?.toString(),
      expiresIn: (json['expires_in'] as num?)?.toInt(),
      refreshExpiresIn: (json['refresh_expires_in'] as num?)?.toInt(),
    );
  }

  final AuthUserModel? user;
  final String? token;
  final String? tokenType;
  final String? refreshToken;
  final int? expiresIn;
  final int? refreshExpiresIn;

  Map<String, dynamic> toJson() {
    return {
      'user': user?.toJson(),
      'token': token,
      'token_type': tokenType,
      'refresh_token': refreshToken,
      'expires_in': expiresIn,
      'refresh_expires_in': refreshExpiresIn,
    };
  }
}
