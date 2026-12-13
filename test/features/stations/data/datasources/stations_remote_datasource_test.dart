import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/stations/data/datasources/stations_remote_datasource.dart';

class _RecordingAdapter implements HttpClientAdapter {
  _RecordingAdapter(this._handler);

  final ResponseBody Function(RequestOptions options) _handler;
  final List<RequestOptions> requests = [];

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return _handler(options);
  }
}

void main() {
  test(
    'StationsRemoteDataSourceImpl parses /assignments data and status_counts',
    () async {
      final adapter = _RecordingAdapter((_) {
        return ResponseBody.fromString(
          jsonEncode({
            'success': true,
            'code': 'ok',
            'message': 'OK',
            'data': [
              {
                'id': 'st-1',
                'code': 'VG-BKS-00001',
                'name': 'Stasiun Bekasi 1',
                'facility_type': {'id': 'EVCS', 'name': 'EVCS'},
                'status': {'id': 'OPERATIONAL', 'name': 'Go Live'},
                'coordinates': {'latitude': -6.2383, 'longitude': 106.9756},
                'address': 'Jl. Sudirman',
                'province_id': 'p-1',
                'city_id': 'c-1',
                'province': 'Jawa Barat',
                'city': 'Bekasi',
                'power_capacity_kw': 120,
                'socket_types': 'CCS2',
                'slot_count': 4,
                'operational_hours': '24 jam',
                'vendor_name': 'PT Contoh',
                'landlord_type': {'id': 'SWASTA', 'name': 'Swasta'},
                'latest_inspection': null,
              },
            ],
            'meta': {
              'current_page': 1,
              'per_page': 1,
              'total': 12,
              'last_page': 12,
              'status_counts': {
                'OPERATIONAL': 7,
                'CONSTRUCTION': 3,
                'ON_HOLD': 2,
              },
            },
          }),
          200,
          headers: {
            Headers.contentTypeHeader: [Headers.jsonContentType],
          },
        );
      });

      final dio = Dio()..httpClientAdapter = adapter;
      final dataSource = StationsRemoteDataSourceImpl(ApiClient(dio));

      final page = await dataSource.fetchAssignments(
        search: 'bekasi',
        status: 'OPERATIONAL',
        page: 1,
        perPage: 1,
      );

      expect(adapter.requests.single.path, '/assignments');
      expect(adapter.requests.single.queryParameters, {
        'page': 1,
        'per_page': 1,
        'search': 'bekasi',
        'status': 'OPERATIONAL',
      });
      expect(page.items, hasLength(1));
      expect(page.items.first.code, 'VG-BKS-00001');
      expect(page.total, 12);
      expect(page.lastPage, 12);
      expect(page.statusCounts, {
        'OPERATIONAL': 7,
        'CONSTRUCTION': 3,
        'ON_HOLD': 2,
      });
    },
  );
}
