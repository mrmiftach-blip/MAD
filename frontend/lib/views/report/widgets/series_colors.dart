import 'package:flutter/material.dart';

import '../../../core/constants/parameters.dart';
import '../../../core/theme/app_theme.dart';

/// Warna tiap parameter terpilih, urut sesuai daftar parameter.
Map<String, Color> seriesColors(Set<String> selected) {
  final keys = kParameters.map((p) => p.key).where(selected.contains).toList();
  return {
    for (var i = 0; i < keys.length; i++)
      keys[i]: AppTheme.chartPalette[i % AppTheme.chartPalette.length],
  };
}
