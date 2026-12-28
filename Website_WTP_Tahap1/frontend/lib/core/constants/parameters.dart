/// Definisi parameter lab. Harus sama dengan
/// backend/src/config/parameters.js
library;

enum RangeType { ph, turbidity, color, freeCl, al, iron, volume, mass }

class ValueRange {
  final double min;
  final double max;
  const ValueRange(this.min, this.max);
}

const Map<RangeType, ValueRange> kRanges = {
  RangeType.ph: ValueRange(5.00, 10.00),
  RangeType.turbidity: ValueRange(0.01, 5.00),
  RangeType.color: ValueRange(0.00, 100.00),
  RangeType.freeCl: ValueRange(0.00, 3.00),
  RangeType.al: ValueRange(0.00, 3.00),
  RangeType.iron: ValueRange(0.00, 3.00),
  RangeType.volume: ValueRange(0.00, 99999999.99),
  RangeType.mass: ValueRange(0.00, 99999999.99),
};

class LabParameter {
  final String key;
  final String group;
  final String label;
  final String unit;
  final RangeType rangeType;

  const LabParameter(this.key, this.group, this.label, this.unit, this.rangeType);

  ValueRange get range => kRanges[rangeType]!;

  /// Range hanya ditampilkan untuk parameter kualitas (bukan m3 / kg)
  bool get hasDisplayRange =>
      rangeType != RangeType.volume && rangeType != RangeType.mass;

  String get fullLabel => '$group - $label${unit.isEmpty ? '' : ' ($unit)'}';
  String get shortLabel {
    final g = group.replaceAll(' Water', '');
    return '$label $g';
  }
}

class WaterGroup {
  static const raw = 'Raw Water';
  static const transfer = 'Transfer Water';
  static const supply = 'Supply Water';
  static const dosed = 'Dosed Water';
  static const filter = 'Filter Water';
  static const treated = 'Treated Water';
  static const finalW = 'Final Water';

  static const all = [raw, transfer, supply, dosed, filter, treated, finalW];
}

const List<LabParameter> kParameters = [
  LabParameter('raw_m3', WaterGroup.raw, 'Volume', 'm³', RangeType.volume),
  LabParameter('raw_ph', WaterGroup.raw, 'pH', '', RangeType.ph),
  LabParameter('raw_turbidity', WaterGroup.raw, 'Turbidity', 'NTU', RangeType.turbidity),
  LabParameter('raw_color', WaterGroup.raw, 'Color', 'PtCo', RangeType.color),

  LabParameter('transfer_m3', WaterGroup.transfer, 'Volume', 'm³', RangeType.volume),
  LabParameter('transfer_ph', WaterGroup.transfer, 'pH', '', RangeType.ph),

  LabParameter('supply_m3', WaterGroup.supply, 'Volume', 'm³', RangeType.volume),
  LabParameter('supply_ph', WaterGroup.supply, 'pH', '', RangeType.ph),
  LabParameter('supply_turbidity', WaterGroup.supply, 'Turbidity', 'NTU', RangeType.turbidity),

  LabParameter('dosed_alum_kg', WaterGroup.dosed, 'Aluminium Sulfate', 'kg', RangeType.mass),
  LabParameter('dosed_lime_kg', WaterGroup.dosed, 'Hydrate Lime', 'kg', RangeType.mass),
  LabParameter('dosed_chlorine_kg', WaterGroup.dosed, 'Chlorine', 'kg', RangeType.mass),

  LabParameter('filter_ph', WaterGroup.filter, 'pH', '', RangeType.ph),
  LabParameter('filter_turbidity', WaterGroup.filter, 'Turbidity', 'NTU', RangeType.turbidity),
  LabParameter('filter_color', WaterGroup.filter, 'Color', 'PtCo', RangeType.color),
  LabParameter('filter_free_cl', WaterGroup.filter, 'Free Chlorine', 'ppm', RangeType.freeCl),
  LabParameter('filter_al', WaterGroup.filter, 'Al', 'ppm', RangeType.al),

  LabParameter('treated_ph', WaterGroup.treated, 'pH', '', RangeType.ph),
  LabParameter('treated_turbidity', WaterGroup.treated, 'Turbidity', 'NTU', RangeType.turbidity),
  LabParameter('treated_color', WaterGroup.treated, 'Color', 'PtCo', RangeType.color),
  LabParameter('treated_free_cl', WaterGroup.treated, 'Free Chlorine', 'ppm', RangeType.freeCl),

  LabParameter('final_ph', WaterGroup.finalW, 'pH', '', RangeType.ph),
  LabParameter('final_turbidity', WaterGroup.finalW, 'Turbidity', 'NTU', RangeType.turbidity),
  LabParameter('final_color', WaterGroup.finalW, 'Color', 'PtCo', RangeType.color),
  LabParameter('final_free_cl', WaterGroup.finalW, 'Free Chlorine', 'ppm', RangeType.freeCl),
  LabParameter('final_al', WaterGroup.finalW, 'Al', 'ppm', RangeType.al),
  LabParameter('final_iron', WaterGroup.finalW, 'Iron', 'ppm', RangeType.iron),
];

final Map<String, LabParameter> kParameterMap = {
  for (final p in kParameters) p.key: p,
};

List<LabParameter> parametersOfGroup(String group) =>
    kParameters.where((p) => p.group == group).toList();
