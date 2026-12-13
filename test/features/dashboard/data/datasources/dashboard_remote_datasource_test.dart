import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vgreen_mobile/core/network/dio_client.dart';
import 'package:vgreen_mobile/features/dashboard/data/datasources/dashboard_remote_datasource.dart';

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
  test('DashboardRemoteDataSourceImpl sends YYYY-MM-DD range and parses /schedules', () async {
    final adapter = _RecordingAdapter((_) {
      return ResponseBody.fromString(
        jsonEncode({
          'success': true,
          'code': 'ok',
          'message': 'OK',
          'data': [
            {
              'id': 'sch-10',
              'date': '2026-12-13',
              'notes': null,
              'area': {'id': 'a-1', 'name': 'Jakarta Selatan'},
              'progress': {'total': 1, 'reported': 0},
              'stations': [
                {
                  'id': 'st-10',
                  'code': 'VG-JKS-00010',
                  'name': 'SPKLU Kemang',
                  'facility_type': {'id': 'EVCS', 'name': 'EVCS'},
                  'status': {'id': 'OPERATIONAL', 'name': 'Go Live'},
                  'address': 'Jl. Kemang Raya',
                  'scheduled_report': null,
                },
              ],
            },
          ],
        }),
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );
    });

    final dio = Dio()..httpClientAdapter = adapter;
    final dataSource = DashboardRemoteDataSourceImpl(ApiClient(dio));

    final result = await dataSource.fetchSchedules(
      from: DateTime(2026, 12, 1),
      to: DateTime(2026, 12, 31),
    );

    expect(adapter.requests.single.path, '/schedules');
    expect(adapter.requests.single.queryParameters, {
      'from': '2026-12-01',
      'to': '2026-12-31',
    });
    expect(result, hasLength(1));
    expect(result.first.id, 'sch-10');
    expect(result.first.stations.single.summary.code, 'VG-JKS-00010');
  });
}
