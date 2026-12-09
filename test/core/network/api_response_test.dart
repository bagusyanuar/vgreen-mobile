import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/network/api_response.dart';

void main() {
  group('ApiResponse', () {
    test('parses success envelope with data and pagination meta', () {
      final json = <String, dynamic>{
        'success': true,
        'message': 'Stations loaded',
        'data': <String, dynamic>{'id': 'st-1', 'name': 'SPKLU Jakarta'},
        'meta': <String, dynamic>{
          'page': 2,
          'limit': 15,
          'total': 42,
          'total_pages': 3,
        },
      };

      final response = ApiResponse<Map<String, dynamic>>.fromJson(
        json,
        (raw) => raw! as Map<String, dynamic>,
      );

      expect(response.success, isTrue);
      expect(response.message, 'Stations loaded');
      expect(response.data?['id'], 'st-1');
      expect(response.meta?.page, 2);
      expect(response.meta?.limit, 15);
      expect(response.meta?.total, 42);
      expect(response.meta?.totalPages, 3);
      expect(response.errors, isNull);
    });

    test(
      'parses V-Green SSI envelope with root code and Laravel pagination meta',
      () {
        final json = <String, dynamic>{
          'success': true,
          'code': 'ok',
          'message': 'Daftar notifikasi berhasil diambil.',
          'data': <Map<String, dynamic>>[
            <String, dynamic>{'id': 'notif-1', 'title': 'Jadwal Baru'},
          ],
          'meta': <String, dynamic>{
            'current_page': 1,
            'per_page': 20,
            'total': 42,
            'last_page': 3,
            'unread_count': 5,
          },
        };

        final response = ApiResponse<List<dynamic>>.fromJson(json);

        expect(response.success, isTrue);
        expect(response.code, 'ok');
        expect(response.message, 'Daftar notifikasi berhasil diambil.');
        expect(response.data, hasLength(1));
        expect(response.meta?.page, 1);
        expect(response.meta?.limit, 20);
        expect(response.meta?.total, 42);
        expect(response.meta?.totalPages, 3);
        expect(response.meta?.unreadCount, 5);
        expect(response.errors, isNull);
      },
    );

    test('parses V-Green SSI Laravel validation error envelope', () {
      final json = <String, dynamic>{
        'success': false,
        'code': 'validation_error',
        'message': 'Tahapan inspeksi wajib dipilih.',
        'data': null,
        'errors': <String, dynamic>{
          'stage': <String>['Tahapan inspeksi wajib dipilih.'],
          'latitude': <String>[
            'Latitude di luar wilayah Indonesia.',
            'Nilai latitude tidak valid.',
          ],
        },
      };

      final response = ApiResponse<Object?>.fromJson(json);

      expect(response.success, isFalse);
      expect(response.code, 'validation_error');
      expect(response.message, 'Tahapan inspeksi wajib dipilih.');
      expect(response.data, isNull);
      expect(response.errors?.details, hasLength(3));
      expect(response.errors?.details[0].field, 'stage');
      expect(
        response.errors?.details[0].message,
        'Tahapan inspeksi wajib dipilih.',
      );
      expect(response.errors?.details[1].field, 'latitude');
      expect(
        response.errors?.details[1].message,
        'Latitude di luar wilayah Indonesia.',
      );
      expect(response.errors?.details[2].field, 'latitude');
      expect(
        response.errors?.details[2].message,
        'Nilai latitude tidak valid.',
      );
    });

    test('parses error envelope with structured and string details', () {
      final json = <String, dynamic>{
        'success': false,
        'message': 'Validasi gagal',
        'errors': <String, dynamic>{
          'code': 'VALIDATION_ERROR',
          'details': <Object>[
            <String, dynamic>{
              'field': 'latitude',
              'message': 'Koordinat wajib diisi',
            },
            'Format payload tidak lengkap',
          ],
        },
      };

      final response = ApiResponse<Object?>.fromJson(json);

      expect(response.success, isFalse);
      expect(response.message, 'Validasi gagal');
      expect(response.data, isNull);
      expect(response.errors?.code, 'VALIDATION_ERROR');
      expect(response.errors?.details, hasLength(2));
      expect(response.errors?.details[0].field, 'latitude');
      expect(response.errors?.details[0].message, 'Koordinat wajib diisi');
      expect(response.errors?.details[1].field, isNull);
      expect(
        response.errors?.details[1].message,
        'Format payload tidak lengkap',
      );
    });
  });
}
