<?php
/** Pintu masuk semua alamat /api/... (pengganti server Node.js). */
if (PHP_VERSION_ID < 80100) {
    http_response_code(503);
    header('Content-Type: application/json; charset=utf-8');
    echo '{"message":"Website ini membutuhkan PHP 8.1 atau lebih baru. Ganti versi PHP di cPanel."}';
    exit;
}
require __DIR__ . '/lib/app.php';
