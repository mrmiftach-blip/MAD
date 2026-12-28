import '../../core/network/api_client.dart';
import '../../core/utils/shift_helper.dart';
import '../models/lab_data_model.dart';

class LabDataRepository {
  LabDataRepository(this._api);
  final ApiClient _api;

  Future<LabDataModel> create(LabDataModel data) async {
    final res = await _api.post('/lab-data', data.toCreateJson()) as Map<String, dynamic>;
    return LabDataModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<LabDataModel> update(int id, LabDataModel data) async {
    final res = await _api.put('/lab-data/$id', data.toUpdateJson()) as Map<String, dynamic>;
    return LabDataModel.fromJson(res['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _api.delete('/lab-data/$id');

  Future<List<LabDataModel>> list({
    required String from,
    required String to,
    WorkShift? shift,
    int limit = 500,
  }) async {
    final res = await _api.get('/lab-data', query: {
      'from': from,
      'to': to,
      'shift': shift?.apiValue,
      'limit': '$limit',
    }) as Map<String, dynamic>;
    return (res['data'] as List)
        .map((e) => LabDataModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
