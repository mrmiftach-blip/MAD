<?php
declare(strict_types=1);

const UNIT = ['pimpinan', 'admin', 'head_production', 'qc_rnd', 'operator', 'maintenance'];
const ROLE = ['superuser', 'admin', 'user', 'viewer'];
// Dipakai saat email tidak ditemukan, supaya waktu responnya sama
const HASH_KOSONG = '$2y$12$CYEiSgHK9CbABPhd6cnWVOoNazZv0cNtc8ek8hKIcGyya6VHhyaHW';

/** Hak akses menu portal menurut role dan unit kerja. */
function hak_akses(array $u): array
{
    $super = $u['role'] === 'superuser';
    return [
        'manageStructure' => $super || in_array($u['unit'], ['pimpinan', 'admin'], true),
        'manageDocuments' => $super || $u['unit'] === 'admin',
        'manageAccounts' => $super,
        'manageSite' => $super,
    ];
}

/** Kunci penanda tangan token. Dibuat otomatis satu kali di api/_data/kunci.php */
function kunci(): string
{
    $file = FOLDER_DATA . '/kunci.php';
    if (!is_file($file)) {
        $sementara = FOLDER_DATA . '/kunci-' . bin2hex(random_bytes(6)) . '.tmp';
        if (!is_writable(FOLDER_DATA)) throw new HttpError(503, 'Folder api/_data tidak bisa ditulis');
        file_put_contents($sementara, "<?php return '" . bin2hex(random_bytes(32)) . "';\n");
        chmod($sementara, 0600);
        // link() gagal jika kunci sudah dibuat permintaan lain, jadi tidak pernah tertimpa
        if (!(function_exists('link') && @link($sementara, $file)) && !is_file($file)) rename($sementara, $file);
        if (is_file($sementara)) unlink($sementara);
    }
    $kunci = require $file;
    if (!is_string($kunci) || strlen($kunci) < 32) throw new HttpError(503, 'File api/_data/kunci.php rusak');
    return $kunci;
}

function b64(string $s): string
{
    return rtrim(strtr(base64_encode($s), '+/', '-_'), '=');
}

function token_buat(array $isi): string
{
    $badan = b64('{"alg":"HS256","typ":"JWT"}') . '.' . b64(json_encode($isi, JSON_THROW_ON_ERROR));
    return $badan . '.' . b64(hash_hmac('sha256', $badan, kunci(), true));
}

function token_baca(string $token): ?array
{
    $bagian = explode('.', $token);
    if (count($bagian) !== 3) return null;
    // Algoritma tidak dibaca dari token, selalu HS256
    if (!hash_equals(b64(hash_hmac('sha256', "$bagian[0].$bagian[1]", kunci(), true)), $bagian[2])) return null;
    $isi = json_decode((string) base64_decode(strtr($bagian[1], '-_', '+/')), true);
    return is_array($isi) && is_int($isi['sub'] ?? null) && ($isi['exp'] ?? 0) > time() ? $isi : null;
}

/** Berubah saat password diganti, sehingga login di perangkat lain ikut berakhir. */
function sidik(string $hash): string
{
    return substr(hash('sha256', $hash), 0, 16);
}

/** Role dan status selalu dibaca dari database, jadi perubahan langsung berlaku. */
function auth_wajib(): array
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if ($header === '') $header = $_SERVER['REDIRECT_HTTP_AUTHORIZATION'] ?? '';
    if ($header === '' && function_exists('getallheaders')) {
        $header = array_change_key_case(getallheaders())['authorization'] ?? '';
    }
    if (!preg_match('/^Bearer (\S+)$/D', $header, $m)) throw new HttpError(401, 'Silakan login terlebih dahulu');
    $isi = token_baca($m[1]);
    $user = $isi ? satu('SELECT id, email, full_name AS name, role, unit, password_hash FROM users WHERE id = ? AND is_active = 1', [$isi['sub']]) : null;
    if (!$user || !hash_equals(sidik($user['password_hash']), (string) ($isi['pwd'] ?? ''))) {
        throw new HttpError(401, 'Sesi tidak valid atau kedaluwarsa, silakan login ulang');
    }
    unset($user['password_hash']);
    $user['id'] = (int) $user['id'];
    return $user;
}

function auth_login(): void
{
    $b = badan();
    $email = strtolower(teks($b['email'] ?? ''));
    $password = is_string($b['password'] ?? null) ? $b['password'] : '';
    if ($email === '' || $password === '') throw new HttpError(400, 'Email dan password wajib diisi');

    // Batas login GAGAL: 20 kali per 15 menit per alamat IP
    $ip = substr((string) ($_SERVER['REMOTE_ADDR'] ?? ''), 0, 45);
    jalankan('DELETE FROM login_attempts WHERE attempted_at < UTC_TIMESTAMP() - INTERVAL 15 MINUTE');
    if ((int) satu('SELECT COUNT(*) AS n FROM login_attempts WHERE ip = ?', [$ip])['n'] >= 20) {
        throw new HttpError(429, 'Terlalu banyak percobaan login, coba lagi nanti');
    }

    $user = satu('SELECT id, email, password_hash, full_name, role, is_active FROM users WHERE email = ?', [$email]);
    $cocok = password_verify($password, $user['password_hash'] ?? HASH_KOSONG);
    if (!$user || !$cocok || !$user['is_active']) {
        jalankan('INSERT INTO login_attempts (ip, attempted_at) VALUES (?, UTC_TIMESTAMP())', [$ip]);
        throw new HttpError(401, 'Email atau password salah');
    }
    $id = (int) $user['id'];
    $jam = max(1, (int) (konfigurasi()['jam_login'] ?? 12));
    kirim([
        'token' => token_buat(['sub' => $id, 'pwd' => sidik($user['password_hash']), 'iat' => time(), 'exp' => time() + $jam * 3600]),
        'user' => ['id' => $id, 'email' => $user['email'], 'name' => $user['full_name'], 'role' => $user['role']],
    ]);
}

function auth_me(array $user): void
{
    kirim(['user' => $user + ['access' => hak_akses($user)]]);
}
