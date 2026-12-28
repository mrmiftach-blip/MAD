import '../constants/parameters.dart';

class Validators {
  Validators._();

  static final _twoDecimals = RegExp(r'^\d+(\.\d{1,2})?$');

  static String? email(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  static String? password(String? v) {
    if ((v ?? '').isEmpty) return 'Password wajib diisi';
    return null;
  }

  /// Password baru (tambah akun / ganti password)
  static String? newPassword(String? v) {
    if ((v ?? '').length < 8) return 'Password minimal 8 karakter';
    return null;
  }

  /// Validasi nilai parameter: boleh kosong, maksimal 2 desimal, dalam range.
  static String? parameter(String? v, LabParameter p) {
    final value = (v ?? '').trim().replaceAll(',', '.');
    if (value.isEmpty) return null;
    if (!_twoDecimals.hasMatch(value)) return 'Angka, maksimal 2 desimal';
    final n = double.parse(value);
    final r = p.range;
    if (n < r.min || n > r.max) {
      return p.hasDisplayRange
          ? 'Di luar range ${r.min.toStringAsFixed(2)} - ${r.max.toStringAsFixed(2)}'
          : 'Tidak boleh negatif';
    }
    return null;
  }
}
