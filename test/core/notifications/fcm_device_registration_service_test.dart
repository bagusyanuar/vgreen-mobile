import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/core/notifications/fcm_device_registration_service.dart';
import 'package:vgreen_mobile/core/notifications/fcm_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('FcmDeviceRegistrationService', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test(
      'registerToken posts /devices and persists returned device id',
      () async {
        final requests = <RequestOptions>[];
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 201,
                  data: {
                    'success': true,
                    'code': 'device_registered',
                    'message': 'OK',
                    'data': {
                      'id': 42,
                      'token': 'fcm-token-123',
                      'platform': 'android',
                    },
                  },
                ),
              );
            },
          ),
        );

        final service = FcmDeviceRegistrationService(
          apiClient: ApiClient(dio),
          fcmService: FcmService(),
        );

        await service.registerToken('fcm-token-123');

        expect(requests, hasLength(1));
        expect(requests.first.method, 'POST');
        expect(requests.first.path, '/devices');
        expect(requests.first.data, {
          'token': 'fcm-token-123',
          'platform': 'android',
        });

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getInt('fcm_registered_device_id'), 42);
        expect(prefs.getString('fcm_registered_device_token'), 'fcm-token-123');
      },
    );

    test(
      'unregisterDevice calls DELETE /devices/{id} and clears stored id',
      () async {
        SharedPreferences.setMockInitialValues({
          'fcm_registered_device_id': 42,
          'fcm_registered_device_token': 'fcm-token-123',
        });

        final requests = <RequestOptions>[];
        final dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1'));
        dio.interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              requests.add(options);
              handler.resolve(
                Response<Map<String, dynamic>>(
                  requestOptions: options,
                  statusCode: 200,
                  data: {
                    'success': true,
                    'code': 'device_deleted',
                    'message': 'OK',
                    'data': null,
                  },
                ),
              );
            },
          ),
        );

        final service = FcmDeviceRegistrationService(
          apiClient: ApiClient(dio),
          fcmService: FcmService(),
        );

        await service.unregisterDevice();

        expect(requests, hasLength(1));
        expect(requests.first.method, 'DELETE');
        expect(requests.first.path, '/devices/42');

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getInt('fcm_registered_device_id'), isNull);
        expect(prefs.getString('fcm_registered_device_token'), isNull);
      },
    );
  });
}
