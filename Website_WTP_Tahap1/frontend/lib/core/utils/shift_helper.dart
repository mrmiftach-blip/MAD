/// Shift kerja ditentukan otomatis dari jam di HP user.
///   Malam : 00:00 - 07:59
///   Pagi  : 08:00 - 15:59
///   Sore  : 16:00 - 23:59
enum WorkShift {
  malam('malam', 'Shift Malam', '00:00 - 08:00'),
  pagi('pagi', 'Shift Pagi', '08:00 - 16:00'),
  sore('sore', 'Shift Sore', '16:00 - 24:00');

  final String apiValue;
  final String label;
  final String hours;
  const WorkShift(this.apiValue, this.label, this.hours);

  static WorkShift fromHour(int hour) {
    if (hour < 8) return WorkShift.malam;
    if (hour < 16) return WorkShift.pagi;
    return WorkShift.sore;
  }

  static WorkShift fromDateTime(DateTime dt) => fromHour(dt.hour);

  static WorkShift? fromApi(String? value) {
    for (final s in WorkShift.values) {
      if (s.apiValue == value) return s;
    }
    return null;
  }
}
