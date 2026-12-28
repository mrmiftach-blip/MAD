import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/parameters.dart';
import '../../../data/models/report_model.dart';

/// Grafik garis gabungan: satu garis per parameter yang dicentang.
/// Sumbu X = waktu (jam/shift/hari/bulan), sumbu Y = nilai rata-rata.
class CombinedLineChart extends StatelessWidget {
  const CombinedLineChart({
    super.key,
    required this.points,
    required this.groupBy,
    required this.colors,
  });

  final List<ReportPoint> points;
  final ReportGroupBy groupBy;

  /// key parameter -> warna (sekaligus daftar parameter yang ditampilkan)
  final Map<String, Color> colors;

  @override
  Widget build(BuildContext context) {
    final keys = colors.keys.toList();
    final theme = Theme.of(context);

    // Rentang sumbu Y dari data yang tampil
    final all = <double>[
      for (final p in points)
        for (final k in keys)
          if (p.values[k] != null) p.values[k]!,
    ];
    if (all.isEmpty) return const SizedBox.shrink();
    var minY = all.reduce(math.min);
    var maxY = all.reduce(math.max);
    final pad = (maxY - minY).abs() < 0.01 ? 1.0 : (maxY - minY) * 0.1;
    minY = math.max(0, minY - pad);
    maxY = maxY + pad;

    final n = points.length;
    final labelEvery = math.max(1, (n / 7).ceil());

    final bars = [
      for (final k in keys)
        LineChartBarData(
          // Titik kosong dilewati agar garis tetap tersambung antar sampel
          spots: [
            for (var i = 0; i < n; i++)
              if (points[i].values[k] != null)
                FlSpot(i.toDouble(), points[i].values[k]!),
          ],
          color: colors[k],
          barWidth: 2.5,
          isCurved: false,
          dotData: FlDotData(show: n <= 48),
        ),
    ];

    return LineChart(
      LineChartData(
        // Sedikit ruang di kiri/kanan agar label tepi tidak terpotong
        minX: n == 1 ? -1 : -0.3,
        maxX: n == 1 ? 1 : n - 0.7,
        minY: minY,
        maxY: maxY,
        lineBarsData: bars,
        gridData: FlGridData(
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) =>
              FlLine(color: theme.dividerColor.withValues(alpha: 0.4), strokeWidth: 1),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border(
            left: BorderSide(color: theme.dividerColor),
            bottom: BorderSide(color: theme.dividerColor),
          ),
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (value, meta) {
                // Sembunyikan label min/max yang tidak jatuh di interval (hindari tumpuk)
                if ((value == meta.max || value == meta.min) &&
                    (value / meta.appliedInterval - (value / meta.appliedInterval).round())
                            .abs() > 0.001) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(value.toStringAsFixed(maxY - minY < 5 ? 2 : 0),
                      style: theme.textTheme.labelSmall),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              interval: 1,
              getTitlesWidget: (value, meta) {
                final i = value.round();
                if (value != i.toDouble() || i < 0 || i >= n || i % labelEvery != 0) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  child: Text(_axisLabel(points[i].label),
                      style: theme.textTheme.labelSmall),
                );
              },
            ),
          ),
        ),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => Colors.black.withValues(alpha: 0.85),
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            getTooltipItems: (spots) {
              return [
                for (var j = 0; j < spots.length; j++)
                  LineTooltipItem(
                    j == 0 ? '${points[spots[j].x.toInt()].label}\n' : '',
                    const TextStyle(color: Colors.white70, fontSize: 11),
                    children: [
                      TextSpan(
                        text: '${kParameterMap[keys[spots[j].barIndex]]!.shortLabel}: '
                            '${spots[j].y.toStringAsFixed(2)}',
                        style: TextStyle(
                          color: colors[keys[spots[j].barIndex]],
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
              ];
            },
          ),
        ),
      ),
    );
  }

  /// Label pendek untuk sumbu X
  String _axisLabel(String label) {
    switch (groupBy) {
      case ReportGroupBy.hour: // 2026-12-05 06:00
        final multiDay = points.first.label.substring(0, 10) !=
            points.last.label.substring(0, 10);
        final time = label.substring(11, 16);
        return multiDay ? '${label.substring(8, 10)}/${label.substring(5, 7)}\n$time' : time;
      case ReportGroupBy.shift: // 2026-12-05 Malam
        return '${label.substring(8, 10)}/${label.substring(5, 7)}\n${label.substring(11)}';
      case ReportGroupBy.day: // 2026-12-05
        return '${label.substring(8, 10)}/${label.substring(5, 7)}';
      case ReportGroupBy.month: // 2026-12
        return '${label.substring(5, 7)}/${label.substring(2, 4)}';
    }
  }
}
