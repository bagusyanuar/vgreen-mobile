import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/features/auth/data/mappers/auth_session_mapper.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';

void main() {
  test('AuthSessionModel.fromJson and mapper translate backend fields', () {
    final model = AuthSessionModel.fromJson({
      'user': {
        'id': 'u-42',
        'name': 'Budi Santoso',
        'email': 'budi@vgreen.id',
        'role_id': 'FIELD_VENDOR',
        'role_name': 'Vendor Lapangan',
        'organization': 'PT Contoh',
        'phone_number': '08123456789',
      },
      'token': '12|acc-token',
      'token_type': 'Bearer',
      'refresh_token': 'ref-token',
      'expires_in': 3600,
      'refresh_expires_in': 2592000,
    });

    final entity = model.toEntity();
    final refreshed = model.toRefreshedTokens();

    expect(entity.user.id, 'u-42');
    expect(entity.user.name, 'Budi Santoso');
    expect(entity.user.email, 'budi@vgreen.id');
    expect(entity.user.role, 'Vendor Lapangan');
    expect(entity.accessToken, '12|acc-token');
    expect(entity.refreshToken, 'ref-token');
    expect(model.expiresIn, 3600);
    expect(model.refreshExpiresIn, 2592000);
    expect(refreshed?.accessToken, '12|acc-token');
    expect(refreshed?.refreshToken, 'ref-token');
  });

  test('AuthSessionMapper falls back to roleId when roleName is null', () {
    const model = AuthSessionModel(
      user: AuthUserModel(
        id: 'u-43',
        name: 'Siti',
        email: 'siti@vgreen.id',
        roleId: 'ADMIN_SSI',
      ),
      token: 'tok-43',
    );

    final entity = model.toEntity();

    expect(entity.user.role, 'ADMIN_SSI');
  });

  test('AuthSessionMapper applies safe fallbacks for missing fields', () {
    const model = AuthSessionModel(
      user: AuthUserModel(email: 'andi@vgreen.id'),
      token: '  tok  ',
      refreshToken: '   ',
    );

    final entity = model.toEntity();

    expect(entity.user.id, '');
    expect(entity.user.name, 'andi');
    expect(entity.user.role, 'surveyor');
    expect(entity.accessToken, 'tok');
    expect(entity.refreshToken, isNull);
    expect(const AuthSessionModel(token: '   ').toRefreshedTokens(), isNull);
  });
}
