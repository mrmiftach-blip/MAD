<?php
declare(strict_types=1);

/**
 * Definisi parameter lab: satu sumber untuk validasi API dan daftar kolom SQL.
 * Harus sama dengan frontend/lib/core/constants/parameters.dart
 */
const RENTANG = [
    'ph' => [5.0, 10.0],
    'turbidity' => [0.01, 5.0],
    'color' => [0.0, 100.0],
    'free_cl' => [0.0, 3.0],
    'al' => [0.0, 3.0],
    'iron' => [0.0, 3.0],
    'volume' => [0.0, 99999999.99], // m3
    'mass' => [0.0, 99999999.99], // kg
];

// kolom => [kelompok, label, satuan, jenis rentang]
const PARAMETER = [
    'raw_m3' => ['Raw Water', 'Volume', 'm³', 'volume'],
    'raw_ph' => ['Raw Water', 'pH', '', 'ph'],
    'raw_turbidity' => ['Raw Water', 'Turbidity', 'NTU', 'turbidity'],
    'raw_color' => ['Raw Water', 'Color', 'PtCo', 'color'],
    'transfer_m3' => ['Transfer Water', 'Volume', 'm³', 'volume'],
    'transfer_ph' => ['Transfer Water', 'pH', '', 'ph'],
    'supply_m3' => ['Supply Water', 'Volume', 'm³', 'volume'],
    'supply_ph' => ['Supply Water', 'pH', '', 'ph'],
    'supply_turbidity' => ['Supply Water', 'Turbidity', 'NTU', 'turbidity'],
    'dosed_alum_kg' => ['Dosed Water', 'Aluminium Sulfate', 'kg', 'mass'],
    'dosed_lime_kg' => ['Dosed Water', 'Hydrate Lime', 'kg', 'mass'],
    'dosed_chlorine_kg' => ['Dosed Water', 'Chlorine', 'kg', 'mass'],
    'filter_ph' => ['Filter Water', 'pH', '', 'ph'],
    'filter_turbidity' => ['Filter Water', 'Turbidity', 'NTU', 'turbidity'],
    'filter_color' => ['Filter Water', 'Color', 'PtCo', 'color'],
    'filter_free_cl' => ['Filter Water', 'Free Chlorine', 'ppm', 'free_cl'],
    'filter_al' => ['Filter Water', 'Al', 'ppm', 'al'],
    'treated_ph' => ['Treated Water', 'pH', '', 'ph'],
    'treated_turbidity' => ['Treated Water', 'Turbidity', 'NTU', 'turbidity'],
    'treated_color' => ['Treated Water', 'Color', 'PtCo', 'color'],
    'treated_free_cl' => ['Treated Water', 'Free Chlorine', 'ppm', 'free_cl'],
    'final_ph' => ['Final Water', 'pH', '', 'ph'],
    'final_turbidity' => ['Final Water', 'Turbidity', 'NTU', 'turbidity'],
    'final_color' => ['Final Water', 'Color', 'PtCo', 'color'],
    'final_free_cl' => ['Final Water', 'Free Chlorine', 'ppm', 'free_cl'],
    'final_al' => ['Final Water', 'Al', 'ppm', 'al'],
    'final_iron' => ['Final Water', 'Iron', 'ppm', 'iron'],
];

function daftar_parameter(string $awalan = ''): array
{
    $hasil = [];
    foreach (PARAMETER as $key => [$group, $label, $unit, $jenis]) {
        if ($awalan !== '' && !str_starts_with($key, $awalan)) continue;
        [$min, $max] = RENTANG[$jenis];
        $hasil[] = ['key' => $key, 'group' => $group, 'label' => $label, 'unit' => $unit, 'rangeType' => $jenis, 'min' => $min, 'max' => $max];
    }
    return $hasil;
}
