<?php
declare(strict_types=1);

const SHIFT = ['malam', 'pagi', 'sore'];

function shift_dari_jam(string $jam): string
{
    return SHIFT[intdiv((int) substr($jam, 0, 2), 8)];
}

function filter_shift(): ?string
{
    $s = $_GET['shift'] ?? '';
    if ($s === '' || $s === 'all') return null;
    if (!in_array($s, SHIFT, true)) throw new HttpError(400, 'Shift harus malam, pagi, atau sore');
    return $s;
}

/** Kosong boleh. Isi harus angka, maksimal 2 desimal, dan di dalam rentang. */
function validasi_nilai(mixed $nilai, bool $sebagian = false): array
{
    $nilai ??= [];
    if (!is_array($nilai) || ($nilai && array_is_list($nilai))) {
        throw new HttpError(400, 'Input tidak valid', ['values' => 'Format values tidak valid']);
    }
    $bersih = $salah = [];
    foreach (array_diff_key($nilai, PARAMETER) as $key => $_) $salah[$key] = 'Parameter tidak dikenal';
    foreach (PARAMETER as $key => [$grup, $label, , $jenis]) {
        if ($sebagian && !array_key_exists($key, $nilai)) continue;
        $v = $nilai[$key] ?? null;
        if ($v === null || $v === '') {
            $bersih[$key] = null;
            continue;
        }
        $s = is_scalar($v) && !is_bool($v) ? trim((string) $v) : '';
        [$min, $max] = RENTANG[$jenis];
        if (!preg_match('/^-?\d+(\.\d{1,2})?$/D', $s)) {
            $salah[$key] = "$grup $label: harus angka, maksimal 2 desimal";
        } elseif ((float) $s < $min || (float) $s > $max) {
            $salah[$key] = sprintf('%s %s: harus antara %.2F - %.2F', $grup, $label, $min, $max);
        } else {
            $bersih[$key] = $s;
        }
    }
    pastikan($salah, 'Input tidak valid');
    return $bersih;
}

function catatan(array $b): ?string
{
    $c = is_string($b['notes'] ?? null) ? $b['notes'] : '';
    return $c === '' ? null : (string) preg_replace('/^(.{1000}).*$/us', '$1', $c);
}

function lab_baris(array $r): array
{
    foreach (['id', 'tz_offset_minutes', 'created_by', 'updated_by'] as $k) {
        if ($r[$k] !== null) $r[$k] = (int) $r[$k];
    }
    return angka_parameter($r);
}

function angka_parameter(array $r): array
{
    foreach ($r as $k => $v) {
        if ($v !== null && isset(PARAMETER[$k])) $r[$k] = (float) $v;
    }
    return $r;
}

function lab_select(): string
{
    return "SELECT d.id, DATE_FORMAT(d.recorded_at, '%Y-%m-%dT%H:%i:%sZ') AS recorded_at, d.local_date,
        TIME_FORMAT(d.local_time, '%H:%i') AS local_time, d.tz_offset_minutes, d.shift,
        d." . implode(', d.', array_keys(PARAMETER)) . ",
        d.notes, d.created_by, cu.full_name AS created_by_name, d.updated_by, uu.full_name AS updated_by_name,
        d.created_at, d.updated_at
        FROM lab_data d JOIN users cu ON cu.id = d.created_by LEFT JOIN users uu ON uu.id = d.updated_by";
}

function lab_cari(int $id): array
{
    $r = satu(lab_select() . ' WHERE d.id = ?', [$id]);
    if (!$r) throw new HttpError(404, 'Data tidak ditemukan');
    return lab_baris($r);
}

function lab_parameters(): void
{
    kirim(['parameters' => daftar_parameter()]);
}

function lab_create(array $user): void
{
    $b = badan();
    $tanggal = $b['local_date'] ?? null;
    $jam = $b['local_time'] ?? null;
    $offset = $b['tz_offset_minutes'] ?? 420;
    $salah = [];
    if (!tanggal_valid($tanggal)) $salah['local_date'] = 'Tanggal harus format YYYY-MM-DD';
    if (!is_string($jam) || !preg_match('/^([01]\d|2[0-3]):[0-5]\d(:[0-5]\d)?$/D', $jam)) $salah['local_time'] = 'Jam harus format HH:mm';
    if (!is_numeric($offset) || (int) $offset != $offset || $offset < -720 || $offset > 840) $salah['tz_offset_minutes'] = 'Offset timezone tidak valid';
    pastikan($salah, 'Waktu tidak valid');

    $shift = shift_dari_jam($jam);
    if (!empty($b['shift']) && $b['shift'] !== $shift) throw new HttpError(400, "Shift tidak sesuai jam ($jam = shift $shift)");
    $nilai = validasi_nilai($b['values'] ?? null);
    if (!array_filter($nilai, fn ($v) => $v !== null)) throw new HttpError(400, 'Isi minimal satu parameter');

    $utc = gmdate('Y-m-d H:i:s', (int) strtotime("$tanggal $jam UTC") - (int) $offset * 60);
    $isi = [
        'recorded_at' => $utc, 'local_date' => $tanggal, 'local_time' => $jam, 'tz_offset_minutes' => (int) $offset,
        'shift' => $shift, 'notes' => catatan($b), 'created_by' => $user['id'],
    ] + $nilai;
    jalankan('INSERT INTO lab_data (' . implode(', ', array_keys($isi)) . ') VALUES (' . implode(', ', array_fill(0, count($isi), '?')) . ')', array_values($isi));
    kirim(['data' => lab_cari((int) db()->lastInsertId())], 201);
}

function lab_list(): void
{
    $syarat = $isi = [];
    foreach (['from' => '>=', 'to' => '<='] as $nama => $tanda) {
        $v = $_GET[$nama] ?? '';
        if ($v === '') continue;
        if (!tanggal_valid($v)) throw new HttpError(400, "Parameter $nama tidak valid");
        $syarat[] = "d.local_date $tanda ?";
        $isi[] = $v;
    }
    if ($shift = filter_shift()) {
        $syarat[] = 'd.shift = ?';
        $isi[] = $shift;
    }
    $where = $syarat ? ' WHERE ' . implode(' AND ', $syarat) : '';
    $bulat = fn (string $k, int $awal): int => is_numeric($_GET[$k] ?? null) && (int) $_GET[$k] !== 0 ? (int) $_GET[$k] : $awal;
    $page = min(1000000, max(1, $bulat('page', 1)));
    $limit = min(500, max(1, $bulat('limit', 100)));
    $lewati = ($page - 1) * $limit;
    $total = (int) satu("SELECT COUNT(*) AS n FROM lab_data d$where", $isi)['n'];
    $data = baris(lab_select() . "$where ORDER BY d.local_date DESC, d.local_time DESC, d.id DESC LIMIT $limit OFFSET $lewati", $isi);
    kirim(['data' => array_map('lab_baris', $data), 'page' => $page, 'limit' => $limit, 'total' => $total]);
}

function lab_get(array $_, string $id): void
{
    kirim(['data' => lab_cari(nomor_id($id))]);
}

function lab_update(array $user, string $id): void
{
    $id = nomor_id($id);
    $b = badan();
    $isi = validasi_nilai($b['values'] ?? null, true);
    if (array_key_exists('notes', $b)) $isi['notes'] = catatan($b);
    if (!$isi) throw new HttpError(400, 'Tidak ada data yang diubah');
    lab_cari($id);
    $isi['updated_by'] = $user['id'];
    jalankan('UPDATE lab_data SET ' . implode(' = ?, ', array_keys($isi)) . ' = ? WHERE id = ?', [...array_values($isi), $id]);
    kirim(['data' => lab_cari($id)]);
}

function lab_remove(array $_, string $id): void
{
    if (!jalankan('DELETE FROM lab_data WHERE id = ?', [nomor_id($id)])->rowCount()) throw new HttpError(404, 'Data tidak ditemukan');
    kirim(null, 204);
}

/** Rata-rata tiap parameter per jam, shift, hari, atau bulan. */
function lab_report(): void
{
    $label = [
        'hour' => "CONCAT(DATE_FORMAT(d.local_date, '%Y-%m-%d'), ' ', LPAD(HOUR(d.local_time), 2, '0'), ':00')",
        'shift' => "CONCAT(DATE_FORMAT(d.local_date, '%Y-%m-%d'), ' ', CASE d.shift WHEN 'malam' THEN 'Malam' WHEN 'pagi' THEN 'Pagi' ELSE 'Sore' END)",
        'day' => "DATE_FORMAT(d.local_date, '%Y-%m-%d')",
        'month' => "DATE_FORMAT(d.local_date, '%Y-%m')",
    ];
    $per = ($_GET['group_by'] ?? '') ?: 'day';
    if (!is_string($per) || !isset($label[$per])) throw new HttpError(400, 'group_by harus hour, shift, day, atau month');
    $from = $_GET['from'] ?? null;
    $to = $_GET['to'] ?? null;
    if (!tanggal_valid($from) || !tanggal_valid($to)) throw new HttpError(400, 'Parameter from dan to wajib (YYYY-MM-DD)');
    if ($from > $to) throw new HttpError(400, 'Tanggal from harus <= to');
    $shift = filter_shift();

    $kolom = array_keys(PARAMETER);
    if (is_string($_GET['params'] ?? null) && $_GET['params'] !== '') {
        $kolom = array_values(array_unique(array_filter(array_map('trim', explode(',', $_GET['params'])))));
        $asing = array_diff($kolom, array_keys(PARAMETER));
        if ($asing) throw new HttpError(400, 'Parameter tidak dikenal: ' . implode(', ', $asing));
    }
    // $kolom sudah dicocokkan dengan daftar parameter, jadi aman disisipkan ke SQL
    $rata = implode('', array_map(fn ($k) => ", ROUND(AVG(d.$k), 2) AS $k", $kolom));
    $data = baris(
        "SELECT {$label[$per]} AS label, DATE_FORMAT(MIN(d.recorded_at), '%Y-%m-%dT%H:%i:%sZ') AS start_at, COUNT(*) AS samples$rata
         FROM lab_data d WHERE d.local_date BETWEEN ? AND ?" . ($shift ? ' AND d.shift = ?' : '') . '
         GROUP BY label ORDER BY MIN(d.local_date), MIN(d.local_time)',
        $shift ? [$from, $to, $shift] : [$from, $to],
    );
    $data = array_map(fn ($r) => ['samples' => (int) $r['samples']] + angka_parameter($r), $data);
    kirim(['group_by' => $per, 'from' => $from, 'to' => $to, 'shift' => $shift, 'params' => $kolom, 'data' => $data]);
}
