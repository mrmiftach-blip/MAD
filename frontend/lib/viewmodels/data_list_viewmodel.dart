import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../core/utils/formatters.dart';
import '../core/utils/shift_helper.dart';
import '../data/models/lab_data_model.dart';
import '../data/repositories/lab_data_repository.dart';

/// Daftar data mentah (untuk admin: edit & hapus)
class DataListViewModel extends ChangeNotifier {
  DataListViewModel(this._repo) {
    final t = DateTime.now();
    _date = DateTime(t.year, t.month, t.day);
  }

  final LabDataRepository _repo;

  late DateTime _date;
  WorkShift? _shift;
  List<LabDataModel> _items = [];
  bool _isLoading = false;
  String? _error;

  DateTime get date => _date;
  WorkShift? get shift => _shift;
  List<LabDataModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void setDate(DateTime d) {
    _date = d;
    load();
  }

  void setShift(WorkShift? s) {
    _shift = s;
    load();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final d = Fmt.apiDate(_date);
      _items = await _repo.list(from: d, to: d, shift: _shift);
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<String?> delete(int id) async {
    try {
      await _repo.delete(id);
      _items = _items.where((e) => e.id != id).toList();
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    }
  }
}
