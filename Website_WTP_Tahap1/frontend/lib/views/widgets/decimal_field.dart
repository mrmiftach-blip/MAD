import 'package:flutter/material.dart';

import '../../core/constants/parameters.dart';
import '../../core/utils/decimal_input_formatter.dart';
import '../../core/utils/validators.dart';

/// Field angka 2 desimal dengan validasi range parameter.
class DecimalField extends StatelessWidget {
  const DecimalField({
    super.key,
    required this.parameter,
    required this.controller,
    this.serverError,
    this.onChanged,
    this.textInputAction = TextInputAction.next,
  });

  final LabParameter parameter;
  final TextEditingController controller;
  final String? serverError;
  final ValueChanged<String>? onChanged;
  final TextInputAction textInputAction;

  @override
  Widget build(BuildContext context) {
    final r = parameter.range;
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [DecimalInputFormatter(decimals: 2)],
      textInputAction: textInputAction,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      onChanged: onChanged,
      // Saat keluar dari field, rapikan menjadi 2 desimal (7.2 -> 7.20)
      onTapOutside: (_) => _normalize(),
      onEditingComplete: () {
        _normalize();
        FocusScope.of(context).nextFocus();
      },
      decoration: InputDecoration(
        labelText: parameter.label,
        hintText: '0.00',
        suffixText: parameter.unit.isEmpty ? null : parameter.unit,
        helperText: parameter.hasDisplayRange
            ? '${r.min.toStringAsFixed(2)} - ${r.max.toStringAsFixed(2)}'
            : '≥ 0.00',
        errorText: serverError,
        errorMaxLines: 2,
      ),
      validator: (v) => Validators.parameter(v, parameter),
    );
  }

  void _normalize() {
    final v = double.tryParse(controller.text);
    if (v != null) {
      final fixed = v.toStringAsFixed(2);
      if (fixed != controller.text) controller.text = fixed;
    }
  }
}
