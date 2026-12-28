<?php
declare(strict_types=1);

const BAGIAN = ['pimpinan', 'administrasi', 'produksi', 'maintenance'];
const KONTAK = ['alamat', 'telepon', 'email'];

/** Ringkasan hari ini. Waktu pabrik = WIB (UTC+7). */
function dashboard(): void
{
    $wib = time() + 7 * 3600;
    $hari = gmdate('Y-m-d', $wib);
    $kini = shift_dari_jam(gmdate('H', $wib));
    $final = daftar_parameter('final_');
    $kolom = implode(', ', array_column($final, 'key'));

    $jumlah = array_column(baris('SELECT shift, COUNT(*) AS n FROM lab_data WHERE local_date = ? GROUP BY shift', [$hari]), 'n', 'shift');
    $akhir = satu("SELECT local_date, TIME_FORMAT(local_time, '%H:%i') AS local_time, $kolom FROM lab_data
        WHERE COALESCE($kolom) IS NOT NULL ORDER BY recorded_at DESC, id DESC LIMIT 1");
    $menit = satu('SELECT TIMESTAMPDIFF(MINUTE, MAX(recorded_at), UTC_TIMESTAMP()) AS m FROM lab_data')['m'];
    $orang = satu('SELECT COUNT(*) AS total, COALESCE(SUM(name IS NULL), 0) AS vacant FROM personnel');

    $shifts = [];
    foreach (['malam' => 'Shift Malam', 'pagi' => 'Shift Pagi', 'sore' => 'Shift Sore'] as $key => $label) {
        $shifts[] = ['key' => $key, 'label' => $label, 'start' => 8 * count($shifts), 'current' => $key === $kini, 'samples' => (int) ($jumlah[$key] ?? 0)];
    }
    kirim([
        'today' => $hari,
        'shifts' => $shifts,
        'minutes_since_last' => $menit === null ? null : (int) $menit,
        'latest' => $akhir ? [
            'date' => $akhir['local_date'],
            'time' => $akhir['local_time'],
            'values' => array_map(fn ($p) => [
                'key' => $p['key'], 'label' => $p['label'], 'unit' => $p['unit'], 'min' => $p['min'], 'max' => $p['max'],
                'value' => $akhir[$p['key']] === null ? null : (float) $akhir[$p['key']],
            ], $final),
        ] : null,
        'personnel' => ['total' => (int) $orang['total'], 'vacant' => (int) $orang['vacant']],
    ]);
}

// ------------------------------------------------------- struktur dan personel
function personel_baca(): array
{
    $b = badan();
    $r = ['section' => $b['section'] ?? null, 'team' => teks($b['team'] ?? ''), 'position' => teks($b['position'] ?? ''), 'name' => teks($b['name'] ?? '') ?: null];
    $salah = [];
    if (!in_array($r['section'], BAGIAN, true)) $salah['section'] = 'Bagian tidak valid';
    if ($r['position'] === '') $salah['position'] = 'Jabatan wajib diisi';
    if (panjang($r['position']) > 80) $salah['position'] = 'Jabatan maksimal 80 karakter';
    if (panjang($r['team']) > 60) $salah['team'] = 'Tim maksimal 60 karakter';
    if ($r['name'] !== null && panjang($r['name']) > 100) $salah['name'] = 'Nama maksimal 100 karakter';
    pastikan($salah);
    return $r;
}

function personel_cari(string|int $id): array
{
    $r = satu('SELECT id, section, team, position, name FROM personnel WHERE id = ?', [nomor_id((string) $id)]);
    if (!$r) throw new HttpError(404, 'Posisi tidak ditemukan');
    return ['id' => (int) $r['id']] + $r;
}

function personel_list(): void
{
    $data = baris('SELECT id, section, team, position, name FROM personnel ORDER BY section, sort_order, id');
    kirim(['data' => array_map(fn ($r) => ['id' => (int) $r['id']] + $r, $data)]);
}

function personel_create(): void
{
    $r = personel_baca();
    // Posisi baru diletakkan setelah anggota terakhir tim yang sama
    $akhir = (int) satu('SELECT COALESCE(MAX(CASE WHEN team = ? THEN sort_order END), MAX(sort_order), 0) AS n FROM personnel WHERE section = ?', [$r['team'], $r['section']])['n'];
    jalankan('INSERT INTO personnel (section, team, position, name, sort_order) VALUES (?, ?, ?, ?, ?)', [...array_values($r), $akhir + 1]);
    kirim(['data' => personel_cari((int) db()->lastInsertId())], 201);
}

function personel_update(array $_, string $id): void
{
    $lama = personel_cari($id);
    jalankan('UPDATE personnel SET section = ?, team = ?, position = ?, name = ? WHERE id = ?', [...array_values(personel_baca()), $lama['id']]);
    kirim(['data' => personel_cari($lama['id'])]);
}

function personel_remove(array $_, string $id): void
{
    jalankan('DELETE FROM personnel WHERE id = ?', [personel_cari($id)['id']]);
    kirim(null, 204);
}

// ------------------------------------------------------- kontak halaman depan
function situs_baca(): array
{
    $ada = array_column(baris('SELECT setting_key, setting_value FROM site_settings'), 'setting_value', 'setting_key');
    return array_map(fn ($k) => $ada[$k] ?? '', array_combine(KONTAK, KONTAK));
}

function situs_get(): void
{
    kirim(['data' => situs_baca()]);
}

function situs_update(): void
{
    $isi = [];
    foreach (array_intersect(KONTAK, array_keys(badan())) as $k) {
        $isi[$k] = teks(badan()[$k]);
        if (panjang($isi[$k]) > 255) throw new HttpError(400, "Isi $k maksimal 255 karakter");
    }
    if (($isi['email'] ?? '') !== '' && !preg_match('/^[^@\s]+@[^@\s]+\.[^@\s]+$/D', $isi['email'])) throw new HttpError(400, 'Format email tidak valid');
    foreach ($isi as $k => $v) {
        jalankan('INSERT INTO site_settings (setting_key, setting_value) VALUES (?, ?) ON DUPLICATE KEY UPDATE setting_value = VALUES(setting_value)', [$k, $v]);
    }
    kirim(['data' => situs_baca()]);
}
