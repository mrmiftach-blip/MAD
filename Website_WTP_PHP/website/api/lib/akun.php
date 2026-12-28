<?php
declare(strict_types=1);

const KOLOM_AKUN = 'id, email, full_name AS name, role, unit, is_active';

function akun_baris(array $u): array
{
    return ['id' => (int) $u['id'], 'is_active' => (bool) $u['is_active']] + $u;
}

function akun_cari(string|int $id): array
{
    $u = satu('SELECT ' . KOLOM_AKUN . ' FROM users WHERE id = ?', [nomor_id((string) $id)]);
    if (!$u) throw new HttpError(404, 'Akun tidak ditemukan');
    return akun_baris($u);
}

function cek_nama(mixed $v, array &$salah): string
{
    $nama = teks($v);
    if ($nama === '') $salah['name'] = 'Nama wajib diisi';
    elseif (panjang($nama) > 100) $salah['name'] = 'Nama maksimal 100 karakter';
    return $nama;
}

function cek_role(mixed $v, array &$salah): mixed
{
    if (!in_array($v, ROLE, true)) $salah['role'] = 'Role tidak valid';
    return $v;
}

function cek_unit(mixed $v, array &$salah): mixed
{
    if ($v === null || $v === '') return null;
    if (!in_array($v, UNIT, true)) $salah['unit'] = 'Unit kerja tidak valid';
    return $v;
}

function cek_password(mixed $v, array &$salah): string
{
    if (!is_string($v) || panjang($v) < 8) $salah['password'] = 'Password minimal 8 karakter';
    elseif (strlen($v) > 72) $salah['password'] = 'Password terlalu panjang (maksimal 72 karakter)'; // batas bcrypt
    return is_string($v) ? $v : '';
}

function hash_password(string $p): string
{
    return password_hash($p, PASSWORD_BCRYPT, ['cost' => 12]);
}

function akun_list(): void
{
    kirim(['data' => array_map('akun_baris', baris('SELECT ' . KOLOM_AKUN . ' FROM users ORDER BY is_active DESC, full_name, id'))]);
}

function akun_create(): void
{
    $b = badan();
    $salah = [];
    $nama = cek_nama($b['name'] ?? null, $salah);
    $email = strtolower(teks($b['email'] ?? ''));
    if (!preg_match('/^[^@\s]+@[^@\s]+\.[^@\s]+$/D', $email) || strlen($email) > 150) $salah['email'] = 'Format email tidak valid';
    $password = cek_password($b['password'] ?? null, $salah);
    $role = cek_role($b['role'] ?? null, $salah);
    $unit = cek_unit($b['unit'] ?? null, $salah);
    pastikan($salah);
    try {
        jalankan('INSERT INTO users (email, password_hash, full_name, role, unit) VALUES (?, ?, ?, ?, ?)', [$email, hash_password($password), $nama, $role, $unit]);
    } catch (PDOException $e) {
        if (($e->errorInfo[1] ?? 0) === 1062) throw new HttpError(409, 'Email sudah dipakai akun lain', ['email' => 'Email sudah dipakai akun lain']);
        throw $e;
    }
    kirim(['data' => akun_cari((int) db()->lastInsertId())], 201);
}

function akun_update(array $saya, string $id): void
{
    $u = akun_cari($id);
    $b = badan();
    $salah = [];
    $nama = array_key_exists('name', $b) ? cek_nama($b['name'], $salah) : $u['name'];
    $role = array_key_exists('role', $b) ? cek_role($b['role'], $salah) : $u['role'];
    $unit = array_key_exists('unit', $b) ? cek_unit($b['unit'], $salah) : $u['unit'];
    $aktif = array_key_exists('is_active', $b) ? $b['is_active'] : $u['is_active'];
    if (!is_bool($aktif)) $salah['is_active'] = 'Status akun tidak valid';
    pastikan($salah);
    // Supaya selalu ada Super User yang bisa masuk
    if ($u['id'] === $saya['id'] && ($role !== $u['role'] || !$aktif)) {
        throw new HttpError(400, 'Role dan status akun Anda sendiri tidak bisa diubah');
    }
    jalankan('UPDATE users SET full_name = ?, role = ?, unit = ?, is_active = ? WHERE id = ?', [$nama, $role, $unit, (int) $aktif, $u['id']]);
    kirim(['data' => akun_cari($u['id'])]);
}

function akun_password(array $_, string $id): void
{
    $u = akun_cari($id);
    $salah = [];
    $password = cek_password(badan()['password'] ?? null, $salah);
    pastikan($salah);
    jalankan('UPDATE users SET password_hash = ? WHERE id = ?', [hash_password($password), $u['id']]);
    kirim(null, 204);
}
