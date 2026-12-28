import 'package:flutter/services.dart';

/// Hanya izinkan angka dengan maksimal [decimals] digit desimal.
/// Koma otomatis diubah menjadi titik (keyboard Indonesia).
class DecimalInputFormatter extends TextInputFormatter {
  final int decimals;
  DecimalInputFormatter({this.decimals = 2});

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text.replaceAll(',', '.');
    final re = RegExp('^\\d*\\.?\\d{0,$decimals}\$');
    if (!re.hasMatch(text)) return oldValue;
    return newValue.copyWith(text: text);
  }
}
