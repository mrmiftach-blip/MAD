/**
 * (Opsional) Data contoh dari log kertas WTP 1, Sabtu 5 Desember 2026.
 * Jalankan setelah seed user: npm.cmd run seed:sample
 */
const { pool } = require('../src/config/db');

const DATE = '2026-12-05';
// [jam, raw_ph, raw_turb, raw_color, filter_ph, filter_turb, filter_color, filter_free_cl, filter_al,
//  treated_ph, treated_turb, treated_color, treated_free_cl,
//  final_ph, final_turb, final_color, final_free_cl, final_al, final_iron]
const ROWS = [
  ['00:30', 6.07, 1.85, 89, 6.34, 0.66, 19, 0.11, null, 6.42, 0.88, 28, 0.12, 7.98, 0.88, 28, 1.46, null, null],
  ['02:30', null, null, null, null, null, null, null, null, null, null, null, null, 7.42, 0.73, null, null, null, null],
  ['04:30', null, null, null, 6.38, 0.59, 29, 0.09, null, 6.37, 0.72, 36, 0.09, 7.28, 0.56, 14, 1.18, null, null],
  ['06:30', null, null, null, null, null, null, null, null, null, null, null, null, 7.21, 0.38, null, null, null, null],
  ['08:30', 5.33, 1.79, 78, 6.21, 0.19, 8, 0.11, 0.08, 5.64, 1.18, 43, 0.25, 6.40, 0.77, 30, 0.86, null, null],
  ['10:30', null, null, null, null, null, null, null, null, null, null, null, null, 6.90, 0.85, null, null, 0.29, 0.04],
  ['12:30', null, null, null, 6.97, 0.69, 32, 0.09, null, 6.97, 0.48, 10, 0.96, 7.07, 0.48, 17, 1.07, null, null],
  ['14:30', null, null, null, null, null, null, null, null, null, null, null, null, 7.12, 0.94, null, null, null, null],
  ['16:30', 5.70, 1.93, 60, 6.20, 0.67, 25, 0.19, null, 7.36, 0.87, 35, 1.27, 7.39, 0.95, 20, 0.99, null, null],
  ['18:30', null, null, null, null, null, null, null, null, null, null, null, null, 7.34, 0.71, null, 1.22, null, null],
  ['20:30', null, null, null, 6.53, 0.88, 30, 0.16, null, 6.55, 0.60, 21, 0.05, 7.24, 0.81, 19, 1.13, null, null],
  ['22:30', null, null, null, null, null, null, null, null, null, null, null, null, 6.98, 0.69, null, null, null, null],
];
const COLS = ['raw_ph', 'raw_turbidity', 'raw_color', 'filter_ph', 'filter_turbidity', 'filter_color',
  'filter_free_cl', 'filter_al', 'treated_ph', 'treated_turbidity', 'treated_color', 'treated_free_cl',
  'final_ph', 'final_turbidity', 'final_color', 'final_free_cl', 'final_al', 'final_iron'];

const shiftOf = (t) => {
  const h = Number(t.slice(0, 2));
  if (h < 8) return 'malam';
  return h < 16 ? 'pagi' : 'sore';
};

(async () => {
  const [[admin]] = await pool.query("SELECT id FROM users WHERE role = 'admin' ORDER BY id LIMIT 1");
  if (!admin) throw new Error('Jalankan npm.cmd run seed dulu (atau import seed_users.sql)');
  for (const [time, ...vals] of ROWS) {
    // WIB (UTC+7) -> UTC
    const [y, m, d] = DATE.split('-').map(Number);
    const [hh, mm] = time.split(':').map(Number);
    const utc = new Date(Date.UTC(y, m - 1, d, hh - 7, mm)).toISOString().slice(0, 19).replace('T', ' ');
    await pool.query(
      `INSERT INTO lab_data (recorded_at, local_date, local_time, tz_offset_minutes, shift, created_by,
         ${COLS.join(', ')})
       VALUES (?, ?, ?, 420, ?, ?, ${COLS.map(() => '?').join(', ')})`,
      [utc, DATE, time, shiftOf(time), admin.id, ...vals],
    );
  }
  console.log(`${ROWS.length} baris contoh dimasukkan untuk ${DATE}`);
  await pool.end();
})().catch((e) => { console.error(e); process.exit(1); });
