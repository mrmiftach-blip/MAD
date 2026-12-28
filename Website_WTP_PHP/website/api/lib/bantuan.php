<?php
declare(strict_types=1);

const FOLDER_DATA = __DIR__ . '/../_data';

class HttpError extends Exception
{
    public function __construct(int $status, string $pesan, public array $rincian = [])
    {
        parent::__construct($pesan, $status);
    }
}

function kirim(mixed $isi, int $status = 200): never
{
    http_response_code($status);
    header('Cache-Control: private, no-store');
    if ($status !== 204) {
        header('Content-Type: application/json; charset=utf-8');
        echo json_encode($isi, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES | JSON_INVALID_UTF8_SUBSTITUTE | JSON_THROW_ON_ERROR);
    }
    exit;
}

/** Gagalkan permintaan jika ada kolom yang salah. */
function pastikan(array $salah, ?string $pesan = null): void
{
    if ($salah) throw new HttpError(400, $pesan ?? implode('. ', $salah), $salah);
}

function konfigurasi(): array
{
    static $k = null;
    if ($k === null) {
        $file = __DIR__ . '/../konfigurasi.php';
        if (!is_file($file)) throw new HttpError(503, 'File api/konfigurasi.php belum dibuat');
        $k = require $file;
        if (!is_array($k)) throw new HttpError(503, 'Isi api/konfigurasi.php tidak valid');
    }
    return $k;
}

function db(): PDO
{
    static $pdo = null;
    if ($pdo === null) {
        $k = konfigurasi();
        $pdo = new PDO(
            sprintf('mysql:host=%s;port=%d;dbname=%s;charset=utf8mb4', $k['db_host'], $k['db_port'] ?? 3306, $k['db_nama']),
            $k['db_user'],
            $k['db_password'],
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
                PDO::ATTR_EMULATE_PREPARES => false,
            ],
        );
    }
    return $pdo;
}

function jalankan(string $sql, array $isi = []): PDOStatement
{
    $s = db()->prepare($sql);
    $s->execute($isi);
    return $s;
}

function baris(string $sql, array $isi = []): array
{
    return jalankan($sql, $isi)->fetchAll();
}

function satu(string $sql, array $isi = []): ?array
{
    return jalankan($sql, $isi)->fetch() ?: null;
}

/** Isi permintaan dalam bentuk JSON. */
function badan(): array
{
    static $data = null;
    if ($data !== null) return $data;
    if ((int) ($_SERVER['CONTENT_LENGTH'] ?? 0) > 102400) throw new HttpError(413, 'Data yang dikirim terlalu besar');
    $mentah = (string) file_get_contents('php://input');
    if ($mentah === '') return $data = [];
    $hasil = json_decode($mentah, true, 32);
    if (!is_array($hasil)) throw new HttpError(400, 'Body JSON tidak valid');
    return $data = $hasil;
}

function teks(mixed $v): string
{
    return is_string($v) && preg_match('//u', $v) ? trim($v) : '';
}

function panjang(string $s): int
{
    return (int) preg_match_all('/./us', $s);
}

function nomor_id(string $mentah): int
{
    if (!preg_match('/^[1-9]\d{0,9}$/D', $mentah)) throw new HttpError(400, 'ID tidak valid');
    return (int) $mentah;
}

function tanggal_valid(mixed $s): bool
{
    return is_string($s) && preg_match('/^(\d{4})-(\d{2})-(\d{2})$/D', $s, $m)
        && checkdate((int) $m[2], (int) $m[3], (int) $m[1]);
}

/** GET /api/health - pemeriksaan pemasangan, tanpa menampilkan data rahasia. */
function health(): void
{
    $masalah = [];
    if (!extension_loaded('pdo_mysql')) $masalah[] = 'Ekstensi PHP pdo_mysql belum aktif';
    if (!is_writable(FOLDER_DATA)) $masalah[] = 'Folder api/_data tidak bisa ditulis';
    if (!$masalah) {
        try {
            foreach (['users', 'lab_data', 'personnel', 'documents', 'site_settings', 'login_attempts'] as $tabel) {
                jalankan("SELECT 1 FROM $tabel LIMIT 1");
            }
        } catch (HttpError $e) {
            $masalah[] = $e->getMessage();
        } catch (PDOException $e) {
            $kode = (int) ($e->errorInfo[1] ?? $e->getCode());
            $masalah[] = match ($kode) {
                1045 => 'User atau password database salah',
                1044, 1049 => 'Nama database salah, atau user belum ditambahkan ke database',
                1146 => 'Tabel database belum lengkap, import file SQL lewat phpMyAdmin',
                default => 'Database tidak terhubung',
            };
        }
    }
    kirim(['status' => $masalah ? 'ada masalah' : 'ok', 'app' => 'Website WTP', 'php' => PHP_MAJOR_VERSION . '.' . PHP_MINOR_VERSION, 'masalah' => $masalah], $masalah ? 503 : 200);
}
