import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/features/auth/data/mappers/auth_session_mapper.dart';
import 'package:vgreen_mobile/features/auth/data/models/auth_session_model.dart';

void main() {
  test('AuthSessionModel.fromJson and mapper translate snake_case fields', () {
    final model = AuthSessionModel.fromJson({
      'user': {
        'id': 'u-42',
        'full_name': 'Budi Santoso',
        'email': 'budi@vgreen.id',
        'role': 'admin',
      },
      'access_token': 'acc-token',
      'refresh_token': 'ref-token',
    });

    final entity = model.toEntity();

    expect(entity.user.id, 'u-42');
    expect(entity.user.name, 'Budi Santoso');
    expect(entity.user.email, 'budi@vgreen.id');
    expect(entity.user.role, 'admin');
    expect(entity.accessToken, 'acc-token');
    expect(entity.refreshToken, 'ref-token');
  });

  test('AuthSessionMapper applies safe fallbacks for missing fields', () {
    const model = AuthSessionModel(
      user: AuthUserModel(email: 'andi@vgreen.id'),
      accessToken: '  tok  ',
      refreshToken: '   ',
    );

    final entity = model.toEntity();

    expect(entity.user.id, '');
    expect(entity.user.name, 'andi');
    expect(entity.user.role, 'surveyor');
    expect(entity.accessToken, 'tok');
    expect(entity.refreshToken, isNull);
  });
}
