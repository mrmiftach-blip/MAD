import '../../core/network/api_client.dart';
import '../../core/utils/shift_helper.dart';
import '../models/report_model.dart';

class ReportRepository {
  ReportRepository(this._api);
  final ApiClient _api;

  Future<ReportResult> getReport({
    required ReportGroupBy groupBy,
    required String from,
    required String to,
    WorkShift? shift,
    required List<String> params,
  }) async {
    final res = await _api.get('/reports', query: {
      'group_by': groupBy.apiValue,
      'from': from,
      'to': to,
      'shift': shift?.apiValue,
      'params': params.join(','),
    }) as Map<String, dynamic>;

    final keys = (res['params'] as List).cast<String>();
    final points = (res['data'] as List)
        .map((e) => ReportPoint.fromJson(e as Map<String, dynamic>, keys))
        .toList();
    return ReportResult(groupBy, keys, points);
  }
}
