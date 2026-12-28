<?php
// Salin file ini menjadi konfigurasi.php, lalu isi data database dari cPanel.
// Nama database dan user di cPanel selalu punya awalan, contoh: namacpanel_wtp
return [
    'db_host' => 'localhost',
    'db_port' => 3306,
    'db_nama' => 'isi_nama_database',
    'db_user' => 'isi_user_database',
    'db_password' => 'isi_password_database',

    // Lama login sebelum harus masuk lagi
    'jam_login' => 12,
];
