import 'package:flutter/foundation.dart';

import '../core/network/api_exception.dart';
import '../core/utils/formatters.dart';
import '../core/utils/shift_helper.dart';
import '../data/models/report_model.dart';
import '../data/repositories/report_repository.dart';

class ReportViewModel extends ChangeNotifier {
  ReportViewModel(this._repo) {
    _applyDefaultRange();
  }

  final ReportRepository _repo;

  ReportGroupBy _groupBy = ReportGroupBy.hour;
  late DateTime _from;
  late DateTime _to;
  WorkShift? _shift; // null = semua shift

  /// Parameter yang dicentang untuk ditampilkan di grafik
  final Set<String> _selected = {'raw_ph', 'final_ph'};

  ReportResult? _result;
  bool _isLoading = false;
  String? _error;

  ReportGroupBy get groupBy => _groupBy;
  DateTime get from => _from;
  DateTime get to => _to;
  WorkShift? get shift => _shift;
  Set<String> get selected => Set.unmodifiable(_selected);
  ReportResult? get result => _result;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Data untuk grafik: hanya titik yang punya minimal 1 nilai terpilih
  List<ReportPoint> get chartPoints => (_result?.points ?? [])
      .where((p) => _selected.any((k) => p.values[k] != null))
      .toList();

  void _applyDefaultRange() {
    final today = DateTime.now();
    final d = DateTime(today.year, today.month, today.day);
    switch (_groupBy) {
      case ReportGroupBy.hour:
        _from = d;
        _to = d;
      case ReportGroupBy.shift:
        _from = d.subtract(const Duration(days: 6));
        _to = d;
      case ReportGroupBy.day:
        _from = d.subtract(const Duration(days: 29));
        _to = d;
      case ReportGroupBy.month:
        _from = DateTime(d.year, 1, 1);
        _to = d;
    }
  }

  void setGroupBy(ReportGroupBy g) {
    if (g == _groupBy) return;
    _groupBy = g;
    _applyDefaultRange();
    load();
  }

  void setRange(DateTime from, DateTime to) {
    _from = from;
    _to = to;
    load();
  }

  void setShift(WorkShift? s) {
    _shift = s;
    load();
  }

  void toggleParam(String key, bool value) {
    value ? _selected.add(key) : _selected.remove(key);
    notifyListeners(); // tidak perlu request ulang, semua parameter sudah dimuat
  }

  void clearParams() {
    _selected.clear();
    notifyListeners();
  }

  Future<void> load() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _result = await _repo.getReport(
        groupBy: _groupBy,
        from: Fmt.apiDate(_from),
        to: Fmt.apiDate(_to),
        shift: _shift,
        params: const [], // kosong = semua parameter
      );
    } on ApiException catch (e) {
      _error = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
