<?php
declare(strict_types=1);

const FOLDER_DOKUMEN = FOLDER_DATA . '/dokumen';
const UKURAN_MAKS = 15 * 1024 * 1024;
const KATEGORI = ['sop', 'formulir', 'msds', 'laporan', 'lainnya'];
// Jenis file yang boleh diunggah: tipe dan byte awal yang harus cocok
const JENIS_FILE = [
    'pdf' => ['application/pdf', '%PDF'],
    'docx' => ['application/vnd.openxmlformats-officedocument.wordprocessingml.document', "PK\x03\x04"],
    'xlsx' => ['application/vnd.openxmlformats-officedocument.spreadsheetml.sheet', "PK\x03\x04"],
    'pptx' => ['application/vnd.openxmlformats-officedocument.presentationml.presentation', "PK\x03\x04"],
    'doc' => ['application/msword', "\xD0\xCF\x11\xE0"],
    'xls' => ['application/vnd.ms-excel', "\xD0\xCF\x11\xE0"],
    'jpg' => ['image/jpeg', "\xFF\xD8\xFF"],
    'jpeg' => ['image/jpeg', "\xFF\xD8\xFF"],
    'png' => ['image/png', "\x89PNG"],
];

function dokumen_keterangan(array $b): array
{
    $m = [
        'title' => teks($b['title'] ?? ''), 'doc_number' => teks($b['doc_number'] ?? ''), 'category' => $b['category'] ?? null,
        'revision' => teks($b['revision'] ?? ''), 'effective_date' => teks($b['effective_date'] ?? '') ?: null,
    ];
    $salah = [];
    if ($m['title'] === '') $salah['title'] = 'Judul wajib diisi';
    if (panjang($m['title']) > 150) $salah['title'] = 'Judul maksimal 150 karakter';
    if (panjang($m['doc_number']) > 50) $salah['doc_number'] = 'Nomor dokumen maksimal 50 karakter';
    if (panjang($m['revision']) > 20) $salah['revision'] = 'Revisi maksimal 20 karakter';
    if (!in_array($m['category'], KATEGORI, true)) $salah['category'] = 'Kategori tidak valid';
    if ($m['effective_date'] !== null && !tanggal_valid($m['effective_date'])) $salah['effective_date'] = 'Tanggal berlaku tidak valid';
    pastikan($salah);
    return $m;
}

/** Terima isi file, periksa, lalu simpan dengan nama acak. */
function dokumen_simpan(): array
{
    $nama = teks($_GET['file_name'] ?? '');
    $nama = trim((string) preg_replace(['#^.*[/\\\\]#s', '/[\x00-\x1f"]/'], '', $nama));
    $ext = strtolower(pathinfo($nama, PATHINFO_EXTENSION));
    if (!isset(JENIS_FILE[$ext])) throw new HttpError(400, 'Jenis file harus PDF, Word, Excel, PowerPoint, JPG, atau PNG');
    if (panjang($nama) > 200) throw new HttpError(400, 'Nama file terlalu panjang');
    $dikirim = (int) ($_SERVER['CONTENT_LENGTH'] ?? 0);
    if ($dikirim > UKURAN_MAKS) throw new HttpError(413, 'File terlalu besar, maksimal 15 MB');

    if (!is_dir(FOLDER_DOKUMEN)) mkdir(FOLDER_DOKUMEN, 0755, true);
    $simpan = bin2hex(random_bytes(16)) . '.' . $ext;
    $tujuan = FOLDER_DOKUMEN . '/' . $simpan;
    try {
        $masuk = fopen('php://input', 'rb');
        $keluar = fopen($tujuan, 'xb');
        $ukuran = stream_copy_to_stream($masuk, $keluar, UKURAN_MAKS + 1);
        fclose($keluar);
        if ($ukuran > UKURAN_MAKS) throw new HttpError(413, 'File terlalu besar, maksimal 15 MB');
        if (!$ukuran) {
            throw $dikirim ? new HttpError(413, 'File melebihi batas unggah hosting. Naikkan post_max_size di cPanel.') : new HttpError(400, 'File kosong atau tidak terkirim');
        }
        if ($ukuran < $dikirim) throw new HttpError(400, 'File tidak terkirim lengkap, coba lagi');
        $tanda = JENIS_FILE[$ext][1];
        if (file_get_contents($tujuan, false, null, 0, strlen($tanda)) !== $tanda) throw new HttpError(400, "Isi file tidak sesuai dengan jenis .$ext");
    } catch (Throwable $e) {
        dokumen_buang($simpan);
        throw $e;
    }
    return ['file_name' => $nama, 'stored_name' => $simpan, 'size_bytes' => $ukuran];
}

function dokumen_buang(string $simpan): void
{
    $file = FOLDER_DOKUMEN . '/' . basename($simpan);
    if (is_file($file) && !@unlink($file)) error_log("[wtp] gagal menghapus file dokumen $simpan");
}

function dokumen_cari(string $id): array
{
    $d = satu('SELECT id, file_name, stored_name FROM documents WHERE id = ?', [nomor_id($id)]);
    if (!$d) throw new HttpError(404, 'Dokumen tidak ditemukan');
    return $d;
}

function dokumen_ambil(string $akhiran, array $isi = []): array
{
    $data = baris("SELECT d.id, d.title, d.doc_number, d.category, d.revision, d.effective_date, d.file_name, d.size_bytes,
        u.full_name AS uploaded_by_name, d.updated_at FROM documents d JOIN users u ON u.id = d.uploaded_by $akhiran", $isi);
    return array_map(fn ($d) => ['id' => (int) $d['id'], 'size_bytes' => (int) $d['size_bytes']] + $d, $data);
}

function dokumen_list(): void
{
    kirim(['data' => dokumen_ambil('ORDER BY d.category, d.title, d.id')]);
}

function dokumen_create(array $user): void
{
    $isi = dokumen_keterangan($_GET);
    $file = dokumen_simpan();
    $isi += $file + ['uploaded_by' => $user['id']];
    try {
        jalankan('INSERT INTO documents (' . implode(', ', array_keys($isi)) . ') VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', array_values($isi));
    } catch (Throwable $e) {
        dokumen_buang($file['stored_name']);
        throw $e;
    }
    kirim(['data' => dokumen_ambil('WHERE d.id = ?', [(int) db()->lastInsertId()])[0]], 201);
}

function dokumen_update(array $_, string $id): void
{
    $d = dokumen_cari($id);
    jalankan('UPDATE documents SET title = ?, doc_number = ?, category = ?, revision = ?, effective_date = ? WHERE id = ?', [...array_values(dokumen_keterangan(badan())), $d['id']]);
    kirim(['data' => dokumen_ambil('WHERE d.id = ?', [$d['id']])[0]]);
}

function dokumen_replace(array $user, string $id): void
{
    $d = dokumen_cari($id);
    $file = dokumen_simpan();
    try {
        jalankan('UPDATE documents SET file_name = ?, stored_name = ?, size_bytes = ?, uploaded_by = ? WHERE id = ?', [...array_values($file), $user['id'], $d['id']]);
    } catch (Throwable $e) {
        dokumen_buang($file['stored_name']);
        throw $e;
    }
    dokumen_buang($d['stored_name']);
    kirim(['data' => dokumen_ambil('WHERE d.id = ?', [$d['id']])[0]]);
}

function dokumen_download(array $_, string $id): void
{
    $d = dokumen_cari($id);
    $file = FOLDER_DOKUMEN . '/' . basename($d['stored_name']);
    if (!is_file($file)) throw new HttpError(404, 'File dokumen tidak ada di server');
    $aman = preg_replace('/[^\x20-\x7e]|["%\\\\]/', '_', $d['file_name']);
    header('Content-Type: ' . (JENIS_FILE[pathinfo($file, PATHINFO_EXTENSION)][0] ?? 'application/octet-stream'));
    header("Content-Disposition: attachment; filename=\"$aman\"; filename*=UTF-8''" . rawurlencode($d['file_name']));
    header('Content-Length: ' . filesize($file));
    header('Cache-Control: private, no-store');
    while (ob_get_level()) ob_end_clean();
    readfile($file);
}

function dokumen_remove(array $_, string $id): void
{
    $d = dokumen_cari($id);
    jalankan('DELETE FROM documents WHERE id = ?', [$d['id']]);
    dokumen_buang($d['stored_name']);
    kirim(null, 204);
}
