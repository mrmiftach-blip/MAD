const db = require('../config/db');
const HttpError = require('../utils/httpError');
const { PARAM_KEYS, PARAMETERS } = require('../config/parameters');
const {
  validateValues, validateDeviceTime, isValidDate, parseShiftFilter,
} = require('../utils/validation');

const SELECT_COLUMNS = `
  d.id,
  DATE_FORMAT(d.recorded_at, '%Y-%m-%dT%H:%i:%sZ') AS recorded_at,
  d.local_date,
  TIME_FORMAT(d.local_time, '%H:%i') AS local_time,
  d.tz_offset_minutes,
  d.shift,
  ${PARAM_KEYS.map((k) => `d.${k}`).join(', ')},
  d.notes,
  d.created_by, cu.full_name AS created_by_name,
  d.updated_by, uu.full_name AS updated_by_name,
  d.created_at, d.updated_at`;

const FROM_JOIN = `
  FROM lab_data d
  JOIN users cu ON cu.id = d.created_by
  LEFT JOIN users uu ON uu.id = d.updated_by`;

function hasAnyValue(clean) {
  return Object.values(clean).some((v) => v !== null);
}

/** Waktu lokal HP -> DATETIME UTC 'YYYY-MM-DD HH:MM:SS' */
function toUtcDatetime(localDate, localTime, offsetMinutes) {
  const [y, m, d] = localDate.split('-').map(Number);
  const [hh, mm, ss = 0] = localTime.split(':').map(Number);
  const ms = Date.UTC(y, m - 1, d, hh, mm, ss) - offsetMinutes * 60000;
  return new Date(ms).toISOString().slice(0, 19).replace('T', ' ');
}

async function findById(id) {
  const rows = await db.query(`SELECT ${SELECT_COLUMNS} ${FROM_JOIN} WHERE d.id = ?`, [id]);
  return rows[0];
}

/** GET /api/parameters */
function listParameters(_req, res) {
  res.json({ parameters: PARAMETERS });
}

/** POST /api/lab-data  (admin, user) */
async function create(req, res) {
  const time = validateDeviceTime(req.body || {});
  const { clean, errors } = validateValues(req.body?.values);
  if (Object.keys(errors).length) throw new HttpError(400, 'Input tidak valid', errors);
  if (!hasAnyValue(clean)) throw new HttpError(400, 'Isi minimal satu parameter');

  const cols = ['recorded_at', 'local_date', 'local_time', 'tz_offset_minutes', 'shift',
    'notes', 'created_by', ...PARAM_KEYS];
  const vals = [
    toUtcDatetime(time.local_date, time.local_time, time.tz_offset_minutes),
    time.local_date, time.local_time, time.tz_offset_minutes, time.shift,
    req.body.notes ? String(req.body.notes).slice(0, 1000) : null,
    req.user.id,
    ...PARAM_KEYS.map((k) => clean[k]),
  ];

  const result = await db.query(
    `INSERT INTO lab_data (${cols.join(', ')}) VALUES (${cols.map(() => '?').join(', ')})`,
    vals,
  );
  res.status(201).json({ data: await findById(result.insertId) });
}

/**
 * GET /api/lab-data?from=YYYY-MM-DD&to=YYYY-MM-DD&shift=pagi&page=1&limit=50
 * (semua role)
 */
async function list(req, res) {
  const { from, to } = req.query;
  const shift = parseShiftFilter(req.query.shift);
  const page = Math.max(1, Number.parseInt(req.query.page, 10) || 1);
  const limit = Math.min(500, Math.max(1, Number.parseInt(req.query.limit, 10) || 100));

  const where = [];
  const params = [];
  if (from) {
    if (!isValidDate(from)) throw new HttpError(400, 'Parameter from tidak valid');
    where.push('d.local_date >= ?'); params.push(from);
  }
  if (to) {
    if (!isValidDate(to)) throw new HttpError(400, 'Parameter to tidak valid');
    where.push('d.local_date <= ?'); params.push(to);
  }
  if (shift) { where.push('d.shift = ?'); params.push(shift); }
  const whereSql = where.length ? `WHERE ${where.join(' AND ')}` : '';

  const [{ total }] = await db.query(`SELECT COUNT(*) AS total FROM lab_data d ${whereSql}`, params);
  const rows = await db.query(
    `SELECT ${SELECT_COLUMNS} ${FROM_JOIN} ${whereSql}
     ORDER BY d.local_date DESC, d.local_time DESC, d.id DESC
     LIMIT ? OFFSET ?`,
    [...params, limit, (page - 1) * limit],
  );
  res.json({ data: rows, page, limit, total: Number(total) });
}

/** GET /api/lab-data/:id */
async function getById(req, res) {
  const id = Number.parseInt(req.params.id, 10);
  if (!id) throw new HttpError(400, 'ID tidak valid');
  const row = await findById(id);
  if (!row) throw new HttpError(404, 'Data tidak ditemukan');
  res.json({ data: row });
}

/** PUT /api/lab-data/:id  (admin) - hanya nilai parameter & catatan */
async function update(req, res) {
  const id = Number.parseInt(req.params.id, 10);
  if (!id) throw new HttpError(400, 'ID tidak valid');
  const { clean, errors } = validateValues(req.body?.values, true);
  if (Object.keys(errors).length) throw new HttpError(400, 'Input tidak valid', errors);

  const sets = [];
  const params = [];
  for (const [k, v] of Object.entries(clean)) {
    sets.push(`${k} = ?`); params.push(v); // k sudah di-whitelist
  }
  if ('notes' in (req.body || {})) {
    sets.push('notes = ?');
    params.push(req.body.notes ? String(req.body.notes).slice(0, 1000) : null);
  }
  if (!sets.length) throw new HttpError(400, 'Tidak ada data yang diubah');

  if (!(await findById(id))) throw new HttpError(404, 'Data tidak ditemukan');
  sets.push('updated_by = ?'); params.push(req.user.id);
  await db.query(`UPDATE lab_data SET ${sets.join(', ')} WHERE id = ?`, [...params, id]);
  res.json({ data: await findById(id) });
}

/** DELETE /api/lab-data/:id  (admin) */
async function remove(req, res) {
  const id = Number.parseInt(req.params.id, 10);
  if (!id) throw new HttpError(400, 'ID tidak valid');
  const result = await db.query('DELETE FROM lab_data WHERE id = ?', [id]);
  if (!result.affectedRows) throw new HttpError(404, 'Data tidak ditemukan');
  res.status(204).end();
}

module.exports = { listParameters, create, list, getById, update, remove };
