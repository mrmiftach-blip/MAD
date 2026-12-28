import 'package:flutter_test/flutter_test.dart';
import 'package:labtrack_pro/core/constants/parameters.dart';
import 'package:labtrack_pro/core/utils/shift_helper.dart';
import 'package:labtrack_pro/core/utils/validators.dart';
import 'package:labtrack_pro/data/models/lab_data_model.dart';

void main() {
  group('Shift otomatis', () {
    test('batas jam shift', () {
      expect(WorkShift.fromHour(0), WorkShift.malam);
      expect(WorkShift.fromHour(7), WorkShift.malam);
      expect(WorkShift.fromHour(8), WorkShift.pagi);
      expect(WorkShift.fromHour(15), WorkShift.pagi);
      expect(WorkShift.fromHour(16), WorkShift.sore);
      expect(WorkShift.fromHour(23), WorkShift.sore);
    });

    test('data baru memakai jam perangkat', () {
      final d = LabDataModel.fromDeviceNow(DateTime(2026, 12, 5, 6, 30), {'raw_ph': 6.07}, null);
      expect(d.localDate, '2026-12-05');
      expect(d.localTime, '06:30');
      expect(d.shift, WorkShift.malam);
      expect(d.toCreateJson()['values'], {'raw_ph': '6.07'});
    });
  });

  group('Validasi range', () {
    final ph = kParameterMap['final_ph']!;
    final turb = kParameterMap['final_turbidity']!;
    final m3 = kParameterMap['raw_m3']!;

    test('pH 5.00 - 10.00', () {
      expect(Validators.parameter('7.25', ph), isNull);
      expect(Validators.parameter('5', ph), isNull);
      expect(Validators.parameter('4.99', ph), isNotNull);
      expect(Validators.parameter('10.01', ph), isNotNull);
    });

    test('turbidity minimal 0.01', () {
      expect(Validators.parameter('0.00', turb), isNotNull);
      expect(Validators.parameter('0.01', turb), isNull);
    });

    test('maksimal 2 desimal & kosong boleh', () {
      expect(Validators.parameter('7.123', ph), isNotNull);
      expect(Validators.parameter('', ph), isNull);
      expect(Validators.parameter('7,25', ph), isNull);
    });

    test('m3 tanpa batas atas', () {
      expect(Validators.parameter('1520.50', m3), isNull);
    });
  });
}
