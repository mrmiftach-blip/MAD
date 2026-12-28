const db = require('../config/db');
const HttpError = require('../utils/httpError');
const { PARAM_KEYS } = require('../config/parameters');
const { isValidDate, parseShiftFilter } = require('../utils/validation');

/**
 * Pengelompokan laporan. Nilai tiap parameter = rata-rata (AVG) dalam bucket.
 *   hour  : per jam        (label: 2026-12-05 06:00)
 *   shift : per shift/hari (label: 2026-12-05 Malam)
 *   day   : per hari       (label: 2026-12-05)
 *   month : per bulan      (label: 2026-12)
 * Data dikelompokkan berdasarkan label, diurutkan berdasarkan waktu.
 */
const LABELS = {
  hour: `CONCAT(DATE_FORMAT(d.local_date, '%Y-%m-%d'), ' ', LPAD(HOUR(d.local_time), 2, '0'), ':00')`,
  shift: `CONCAT(DATE_FORMAT(d.local_date, '%Y-%m-%d'), ' ',
            CASE d.shift WHEN 'malam' THEN 'Malam' WHEN 'pagi' THEN 'Pagi' ELSE 'Sore' END)`,
  day: `DATE_FORMAT(d.local_date, '%Y-%m-%d')`,
  month: `DATE_FORMAT(d.local_date, '%Y-%m')`,
};

/**
 * GET /api/reports?group_by=hour|shift|day|month
 *                 &from=YYYY-MM-DD&to=YYYY-MM-DD
 *                 &shift=malam|pagi|sore (opsional)
 *                 &params=raw_ph,final_ph (opsional, default semua)
 */
async function getReport(req, res) {
  const groupBy = req.query.group_by || 'day';
  const label = LABELS[groupBy];
  if (!label) throw new HttpError(400, 'group_by harus hour, shift, day, atau month');

  const { from, to } = req.query;
  if (!isValidDate(from) || !isValidDate(to)) {
    throw new HttpError(400, 'Parameter from dan to wajib (YYYY-MM-DD)');
  }
  if (from > to) throw new HttpError(400, 'Tanggal from harus <= to');
  const shift = parseShiftFilter(req.query.shift);

  let keys = PARAM_KEYS;
  if (req.query.params) {
    keys = String(req.query.params).split(',').map((s) => s.trim()).filter(Boolean);
    const unknown = keys.filter((k) => !PARAM_KEYS.includes(k));
    if (unknown.length) throw new HttpError(400, `Parameter tidak dikenal: ${unknown.join(', ')}`);
  }

  const params = [from, to];
  let shiftSql = '';
  if (shift) { shiftSql = 'AND d.shift = ?'; params.push(shift); }

  // keys sudah di-whitelist dari PARAM_KEYS -> aman disisipkan ke SQL
  const avgCols = keys.map((k) => `ROUND(AVG(d.${k}), 2) AS ${k}`).join(',\n           ');

  const rows = await db.query(
    `SELECT ${label} AS label,
           DATE_FORMAT(MIN(d.recorded_at), '%Y-%m-%dT%H:%i:%sZ') AS start_at,
           COUNT(*) AS samples,
           ${avgCols}
    FROM lab_data d
    WHERE d.local_date BETWEEN ? AND ? ${shiftSql}
    GROUP BY label
    ORDER BY MIN(d.local_date), MIN(d.local_time)`,
    params,
  );
  res.json({
    group_by: groupBy, from, to, shift, params: keys,
    data: rows.map((r) => ({ ...r, samples: Number(r.samples) })),
  });
}

module.exports = { getReport };
