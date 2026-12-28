import '../../core/constants/parameters.dart';
import '../../core/utils/shift_helper.dart';

/// Satu baris data lab (satu waktu sampling).
class LabDataModel {
  final int? id;
  final String localDate; // 2026-12-05
  final String localTime; // 06:30
  final int tzOffsetMinutes;
  final WorkShift shift;

  /// key parameter -> nilai (null = tidak diisi)
  final Map<String, double?> values;
  final String? notes;
  final String? createdByName;
  final String? updatedByName;

  const LabDataModel({
    this.id,
    required this.localDate,
    required this.localTime,
    required this.tzOffsetMinutes,
    required this.shift,
    required this.values,
    this.notes,
    this.createdByName,
    this.updatedByName,
  });

  /// Buat data baru dengan waktu & shift dari jam HP saat ini.
  factory LabDataModel.fromDeviceNow(
      DateTime now, Map<String, double?> values, String? notes) {
    String two(int n) => n.toString().padLeft(2, '0');
    return LabDataModel(
      localDate: '${now.year}-${two(now.month)}-${two(now.day)}',
      localTime: '${two(now.hour)}:${two(now.minute)}',
      tzOffsetMinutes: now.timeZoneOffset.inMinutes,
      shift: WorkShift.fromDateTime(now),
      values: values,
      notes: notes,
    );
  }

  factory LabDataModel.fromJson(Map<String, dynamic> json) {
    final values = <String, double?>{};
    for (final p in kParameters) {
      final v = json[p.key];
      values[p.key] = v == null ? null : (v as num).toDouble();
    }
    return LabDataModel(
      id: (json['id'] as num?)?.toInt(),
      localDate: json['local_date'] as String,
      localTime: json['local_time'] as String,
      tzOffsetMinutes: (json['tz_offset_minutes'] as num?)?.toInt() ?? 420,
      shift: WorkShift.fromApi(json['shift'] as String?) ??
          WorkShift.fromHour(int.parse((json['local_time'] as String).split(':')[0])),
      values: values,
      notes: json['notes'] as String?,
      createdByName: json['created_by_name'] as String?,
      updatedByName: json['updated_by_name'] as String?,
    );
  }

  /// Nilai dikirim sebagai string 2 desimal agar presisi terjaga.
  Map<String, String?> get valuesJson => {
        for (final e in values.entries)
          e.key: e.value?.toStringAsFixed(2),
      };

  Map<String, dynamic> toCreateJson() => {
        'local_date': localDate,
        'local_time': localTime,
        'tz_offset_minutes': tzOffsetMinutes,
        'shift': shift.apiValue,
        'values': valuesJson,
        'notes': notes,
      };

  Map<String, dynamic> toUpdateJson() => {'values': valuesJson, 'notes': notes};

  int get filledCount => values.values.where((v) => v != null).length;
}
