<?php
declare(strict_types=1);

require __DIR__ . '/bantuan.php';
require __DIR__ . '/parameter.php';
require __DIR__ . '/auth.php';
require __DIR__ . '/lab.php';
require __DIR__ . '/akun.php';
require __DIR__ . '/portal.php';
require __DIR__ . '/dokumen.php';

ini_set('display_errors', '0');
set_error_handler(function (int $no, string $msg, string $file, int $line): bool {
    if (!(error_reporting() & $no)) return false;
    throw new ErrorException($msg, 0, $no, $file, $line);
});

const ADMIN = ['superuser', 'admin'];
const PENGISI = ['superuser', 'admin', 'user'];

/** [metode, pola alamat, fungsi, siapa yang boleh]: null = publik, [] = semua yang login */
$rute = [
    ['GET', '/health', 'health', null],
    ['POST', '/auth/login', 'auth_login', null],
    ['GET', '/auth/me', 'auth_me', []],

    ['GET', '/parameters', 'lab_parameters', []],
    ['GET', '/lab-data', 'lab_list', []],
    ['GET', '/lab-data/(\w+)', 'lab_get', []],
    ['POST', '/lab-data', 'lab_create', PENGISI],
    ['PUT', '/lab-data/(\w+)', 'lab_update', ADMIN],
    ['DELETE', '/lab-data/(\w+)', 'lab_remove', ADMIN],
    ['GET', '/reports', 'lab_report', []],

    ['GET', '/users', 'akun_list', 'manageAccounts'],
    ['POST', '/users', 'akun_create', 'manageAccounts'],
    ['PUT', '/users/(\w+)', 'akun_update', 'manageAccounts'],
    ['PUT', '/users/(\w+)/password', 'akun_password', 'manageAccounts'],

    ['GET', '/dashboard', 'dashboard', []],
    ['GET', '/personnel', 'personel_list', []],
    ['POST', '/personnel', 'personel_create', 'manageStructure'],
    ['PUT', '/personnel/(\w+)', 'personel_update', 'manageStructure'],
    ['DELETE', '/personnel/(\w+)', 'personel_remove', 'manageStructure'],

    ['GET', '/documents', 'dokumen_list', []],
    ['GET', '/documents/(\w+)/file', 'dokumen_download', []],
    ['POST', '/documents', 'dokumen_create', 'manageDocuments'],
    ['PUT', '/documents/(\w+)', 'dokumen_update', 'manageDocuments'],
    ['PUT', '/documents/(\w+)/file', 'dokumen_replace', 'manageDocuments'],
    ['DELETE', '/documents/(\w+)', 'dokumen_remove', 'manageDocuments'],

    ['GET', '/site', 'situs_get', null],
    ['PUT', '/site', 'situs_update', 'manageSite'],
];

try {
    $alamat = (string) parse_url($_SERVER['REQUEST_URI'] ?? '', PHP_URL_PATH);
    $alamat = rtrim((string) preg_replace('#^.*?/api(?=/|$)#', '', $alamat), '/');
    foreach ($rute as [$metode, $pola, $fungsi, $izin]) {
        if ($metode !== $_SERVER['REQUEST_METHOD'] || !preg_match("#^$pola$#D", $alamat, $cocok)) continue;
        $user = null;
        if ($izin !== null) {
            $user = auth_wajib();
            $boleh = is_array($izin) ? (!$izin || in_array($user['role'], $izin, true)) : hak_akses($user)[$izin];
            if (!$boleh) throw new HttpError(403, 'Anda tidak memiliki akses untuk aksi ini');
        }
        $fungsi($user, $cocok[1] ?? '');
        exit;
    }
    throw new HttpError(404, 'Endpoint tidak ditemukan');
} catch (HttpError $e) {
    $isi = ['message' => $e->getMessage()];
    if ($e->rincian) $isi['errors'] = $e->rincian;
    kirim($isi, $e->getCode());
} catch (PDOException $e) {
    $kode = (int) ($e->errorInfo[1] ?? $e->getCode());
    if ($kode === 4025 || $kode === 3819) kirim(['message' => 'Nilai di luar range yang diizinkan'], 400);
    error_log('[wtp] ' . $e->getMessage());
    if (in_array($kode, [1044, 1045, 1049, 2002, 2003, 2005, 2006], true)) {
        kirim(['message' => 'Database tidak terhubung. Periksa isi api/konfigurasi.php.'], 503);
    }
    if ($kode === 1146) kirim(['message' => 'Tabel database belum lengkap. Import file SQL lewat phpMyAdmin.'], 503);
    kirim(['message' => 'Terjadi kesalahan pada server'], 500);
} catch (Throwable $e) {
    error_log('[wtp] ' . $e);
    kirim(['message' => 'Terjadi kesalahan pada server'], 500);
}
