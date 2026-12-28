import 'dart:async';

import 'package:flutter/widgets.dart';

import '../core/constants/parameters.dart';
import '../core/network/api_exception.dart';
import '../core/utils/shift_helper.dart';
import '../data/models/lab_data_model.dart';
import '../data/repositories/lab_data_repository.dart';

/// ViewModel form input.
/// - Mode baru: tanggal, jam & shift diambil otomatis dari jam HP saat simpan.
/// - Mode edit (admin): waktu & shift tetap seperti data asli.
class LabInputViewModel extends ChangeNotifier {
  LabInputViewModel(this._repo, {this.existing, DateTime Function()? clock})
      : _clock = clock ?? DateTime.now {
    for (final p in kParameters) {
      final v = existing?.values[p.key];
      controllers[p.key] = TextEditingController(text: v?.toStringAsFixed(2) ?? '');
    }
    notesController.text = existing?.notes ?? '';
    _now = _clock();
    // Perbarui jam & shift di layar setiap 10 detik
    if (!isEdit) {
      _ticker = Timer.periodic(const Duration(seconds: 10), (_) {
        _now = _clock();
        notifyListeners();
      });
    }
  }

  final LabDataRepository _repo;
  final DateTime Function() _clock;
  final LabDataModel? existing;

  final Map<String, TextEditingController> controllers = {};
  final TextEditingController notesController = TextEditingController();
  Timer? _ticker;

  late DateTime _now;
  bool _isSubmitting = false;
  String? _error;
  Map<String, String> _serverErrors = {};

  bool get isEdit => existing != null;
  DateTime get now => _now;
  WorkShift get shift => isEdit ? existing!.shift : WorkShift.fromDateTime(_now);
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;
  String? serverErrorFor(String key) => _serverErrors[key];

  Map<String, double?> _collectValues() => {
        for (final p in kParameters)
          p.key: _parse(controllers[p.key]!.text),
      };

  double? _parse(String s) {
    final t = s.trim().replaceAll(',', '.');
    if (t.isEmpty) return null;
    final v = double.tryParse(t);
    return v == null ? null : (v * 100).roundToDouble() / 100;
  }

  void clearServerError(String key) {
    if (_serverErrors.remove(key) != null) notifyListeners();
  }

  /// Panggil setelah Form.validate() berhasil. Return true jika tersimpan.
  Future<bool> submit() async {
    final values = _collectValues();
    if (values.values.every((v) => v == null)) {
      _error = 'Isi minimal satu parameter';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _error = null;
    _serverErrors = {};
    notifyListeners();

    final notes = notesController.text.trim().isEmpty ? null : notesController.text.trim();
    try {
      if (isEdit) {
        final updated = LabDataModel(
          id: existing!.id,
          localDate: existing!.localDate,
          localTime: existing!.localTime,
          tzOffsetMinutes: existing!.tzOffsetMinutes,
          shift: existing!.shift,
          values: values,
          notes: notes,
        );
        await _repo.update(existing!.id!, updated);
      } else {
        // Ambil jam HP tepat saat tombol simpan ditekan
        _now = _clock();
        await _repo.create(LabDataModel.fromDeviceNow(_now, values, notes));
        _resetForm();
      }
      return true;
    } on ApiException catch (e) {
      _error = e.message;
      _serverErrors = e.fieldErrors;
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  void _resetForm() {
    for (final c in controllers.values) {
      c.clear();
    }
    notesController.clear();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    for (final c in controllers.values) {
      c.dispose();
    }
    notesController.dispose();
    super.dispose();
  }
}
