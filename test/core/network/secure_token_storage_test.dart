import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:vgreen_mobile/core/network/secure_token_storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('SecureTokenStorage saves, reads, caches, and clears tokens', () async {
    final storage = SecureTokenStorage();

    expect(await storage.getAccessToken(), isNull);
    expect(await storage.getRefreshToken(), isNull);

    await storage.saveTokens(
      accessToken: 'access-123',
      refreshToken: 'refresh-456',
    );

    expect(await storage.getAccessToken(), 'access-123');
    expect(await storage.getRefreshToken(), 'refresh-456');

    // A fresh instance should still read persisted values from secure storage.
    final secondInstance = SecureTokenStorage();
    expect(await secondInstance.getAccessToken(), 'access-123');
    expect(await secondInstance.getRefreshToken(), 'refresh-456');

    await secondInstance.clearTokens();
    expect(await secondInstance.getAccessToken(), isNull);
    expect(await secondInstance.getRefreshToken(), isNull);

    final thirdInstance = SecureTokenStorage();
    expect(await thirdInstance.getAccessToken(), isNull);
    expect(await thirdInstance.getRefreshToken(), isNull);
  });
}
