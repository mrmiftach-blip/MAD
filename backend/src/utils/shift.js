/**
 * Shift kerja:
 *   malam : 00:00 - 07:59
 *   pagi  : 08:00 - 15:59
 *   sore  : 16:00 - 23:59
 */
const SHIFTS = ['malam', 'pagi', 'sore'];

function shiftFromHour(hour) {
  if (hour < 8) return 'malam';
  if (hour < 16) return 'pagi';
  return 'sore';
}

/** "HH:mm" atau "HH:mm:ss" -> shift */
function shiftFromTimeString(time) {
  return shiftFromHour(Number(String(time).split(':')[0]));
}

module.exports = { SHIFTS, shiftFromHour, shiftFromTimeString };
