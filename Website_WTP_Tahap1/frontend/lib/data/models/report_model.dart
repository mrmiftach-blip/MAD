/// Pengelompokan laporan
enum ReportGroupBy {
  hour('hour', 'Jam'),
  shift('shift', 'Shift'),
  day('day', 'Hari'),
  month('month', 'Bulan');

  final String apiValue;
  final String label;
  const ReportGroupBy(this.apiValue, this.label);
}

/// Satu titik pada grafik (rata-rata dalam satu bucket waktu)
class ReportPoint {
  final String label; // "2026-12-05 06:00" / "2026-12-05 Malam" / ...
  final int samples;
  final Map<String, double?> values;

  const ReportPoint({
    required this.label,
    required this.samples,
    required this.values,
  });

  factory ReportPoint.fromJson(Map<String, dynamic> json, List<String> keys) =>
      ReportPoint(
        label: json['label'] as String,
        samples: (json['samples'] as num).toInt(),
        values: {
          for (final k in keys)
            k: json[k] == null ? null : (json[k] as num).toDouble(),
        },
      );
}

class ReportResult {
  final ReportGroupBy groupBy;
  final List<String> params;
  final List<ReportPoint> points;

  const ReportResult(this.groupBy, this.params, this.points);
}
