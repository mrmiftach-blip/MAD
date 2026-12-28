/**
 * Definisi parameter lab. SATU sumber kebenaran untuk validasi API
 * dan whitelist kolom SQL (mencegah SQL injection di laporan).
 * Harus sama dengan frontend/lib/core/constants/parameters.dart
 */

const RANGES = {
  ph:        { min: 5.0,  max: 10.0 },
  turbidity: { min: 0.01, max: 5.0 },
  color:     { min: 0.0,  max: 100.0 },
  free_cl:   { min: 0.0,  max: 3.0 },
  al:        { min: 0.0,  max: 3.0 },
  iron:      { min: 0.0,  max: 3.0 },
  volume:    { min: 0.0,  max: 99999999.99 }, // m3
  mass:      { min: 0.0,  max: 99999999.99 }, // kg
};

// [key, group, label, unit, rangeType]
const DEFS = [
  ['raw_m3',            'Raw Water',      'Volume',             'm³',  'volume'],
  ['raw_ph',            'Raw Water',      'pH',                 '',    'ph'],
  ['raw_turbidity',     'Raw Water',      'Turbidity',          'NTU', 'turbidity'],
  ['raw_color',         'Raw Water',      'Color',              'PtCo','color'],

  ['transfer_m3',       'Transfer Water', 'Volume',             'm³',  'volume'],
  ['transfer_ph',       'Transfer Water', 'pH',                 '',    'ph'],

  ['supply_m3',         'Supply Water',   'Volume',             'm³',  'volume'],
  ['supply_ph',         'Supply Water',   'pH',                 '',    'ph'],
  ['supply_turbidity',  'Supply Water',   'Turbidity',          'NTU', 'turbidity'],

  ['dosed_alum_kg',     'Dosed Water',    'Aluminium Sulfate',  'kg',  'mass'],
  ['dosed_lime_kg',     'Dosed Water',    'Hydrate Lime',       'kg',  'mass'],
  ['dosed_chlorine_kg', 'Dosed Water',    'Chlorine',           'kg',  'mass'],

  ['filter_ph',         'Filter Water',   'pH',                 '',    'ph'],
  ['filter_turbidity',  'Filter Water',   'Turbidity',          'NTU', 'turbidity'],
  ['filter_color',      'Filter Water',   'Color',              'PtCo','color'],
  ['filter_free_cl',    'Filter Water',   'Free Chlorine',      'ppm', 'free_cl'],
  ['filter_al',         'Filter Water',   'Al',                 'ppm', 'al'],

  ['treated_ph',        'Treated Water',  'pH',                 '',    'ph'],
  ['treated_turbidity', 'Treated Water',  'Turbidity',          'NTU', 'turbidity'],
  ['treated_color',     'Treated Water',  'Color',              'PtCo','color'],
  ['treated_free_cl',   'Treated Water',  'Free Chlorine',      'ppm', 'free_cl'],

  ['final_ph',          'Final Water',    'pH',                 '',    'ph'],
  ['final_turbidity',   'Final Water',    'Turbidity',          'NTU', 'turbidity'],
  ['final_color',       'Final Water',    'Color',              'PtCo','color'],
  ['final_free_cl',     'Final Water',    'Free Chlorine',      'ppm', 'free_cl'],
  ['final_al',          'Final Water',    'Al',                 'ppm', 'al'],
  ['final_iron',        'Final Water',    'Iron',               'ppm', 'iron'],
];

const PARAMETERS = DEFS.map(([key, group, label, unit, rangeType]) => ({
  key, group, label, unit, rangeType, ...RANGES[rangeType],
}));

const PARAM_KEYS = PARAMETERS.map((p) => p.key);
const PARAM_MAP = Object.fromEntries(PARAMETERS.map((p) => [p.key, p]));

module.exports = { PARAMETERS, PARAM_KEYS, PARAM_MAP, RANGES };
