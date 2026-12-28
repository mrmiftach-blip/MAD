const { PARAMETERS, PARAM_MAP } = require('../config/parameters');
const { SHIFTS, shiftFromTimeString } = require('./shift');
const HttpError = require('./httpError');

const DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const TIME_RE = /^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/;
const TWO_DECIMALS_RE = /^-?\d+(\.\d{1,2})?$/;

function isValidDate(s) {
  if (typeof s !== 'string' || !DATE_RE.test(s)) return false;
  const d = new Date(`${s}T00:00:00Z`);
  return !Number.isNaN(d.getTime()) && d.toISOString().slice(0, 10) === s;
}

/**
 * Validasi nilai parameter.
 * - null / '' / undefined = tidak diisi (boleh)
 * - harus angka dengan maksimal 2 desimal
 * - harus dalam range
 * @param {object} values
 * @param {boolean} partial true untuk update (hanya key yang dikirim)
 * @returns {{ clean: object, errors: object }}
 */
function validateValues(values = {}, partial = false) {
  const clean = {};
  const errors = {};

  if (typeof values !== 'object' || values === null || Array.isArray(values)) {
    return { clean, errors: { values: 'Format values tidak valid' } };
  }

  for (const key of Object.keys(values)) {
    if (!PARAM_MAP[key]) errors[key] = 'Parameter tidak dikenal';
  }

  for (const p of PARAMETERS) {
    if (partial && !(p.key in values)) continue;
    const raw = values[p.key];
    if (raw === undefined || raw === null || raw === '') {
      clean[p.key] = null;
      continue;
    }
    const str = String(raw).trim();
    if (!TWO_DECIMALS_RE.test(str)) {
      errors[p.key] = `${p.group} ${p.label}: harus angka, maksimal 2 desimal`;
      continue;
    }
    const num = Number(str);
    if (num < p.min || num > p.max) {
      errors[p.key] = `${p.group} ${p.label}: harus antara ${p.min.toFixed(2)} - ${p.max.toFixed(2)}`;
      continue;
    }
    clean[p.key] = Math.round(num * 100) / 100;
  }
  return { clean, errors };
}

/**
 * Validasi waktu dari HP. Shift dihitung ulang di server dari jam lokal,
 * jika client mengirim shift yang berbeda -> ditolak.
 */
function validateDeviceTime({ local_date, local_time, tz_offset_minutes, shift }) {
  const errors = {};
  if (!isValidDate(local_date)) errors.local_date = 'Tanggal harus format YYYY-MM-DD';
  if (typeof local_time !== 'string' || !TIME_RE.test(local_time)) {
    errors.local_time = 'Jam harus format HH:mm';
  }
  const offset = tz_offset_minutes === undefined ? 420 : Number(tz_offset_minutes);
  if (!Number.isInteger(offset) || offset < -720 || offset > 840) {
    errors.tz_offset_minutes = 'Offset timezone tidak valid';
  }
  if (Object.keys(errors).length) throw new HttpError(400, 'Waktu tidak valid', errors);

  const computedShift = shiftFromTimeString(local_time);
  if (shift && shift !== computedShift) {
    throw new HttpError(400, `Shift tidak sesuai jam (${local_time} = shift ${computedShift})`);
  }
  return { local_date, local_time, tz_offset_minutes: offset, shift: computedShift };
}

function parseShiftFilter(shift) {
  if (shift === undefined || shift === '' || shift === 'all') return null;
  if (!SHIFTS.includes(shift)) throw new HttpError(400, 'Shift harus malam, pagi, atau sore');
  return shift;
}

module.exports = { validateValues, validateDeviceTime, isValidDate, parseShiftFilter };
