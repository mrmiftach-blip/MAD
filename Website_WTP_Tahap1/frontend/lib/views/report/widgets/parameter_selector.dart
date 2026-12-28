import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/parameters.dart';
import '../../../viewmodels/report_viewmodel.dart';
import 'series_colors.dart';

/// Checkbox untuk memilih parameter yang ditampilkan di grafik gabungan.
class ParameterSelector extends StatelessWidget {
  const ParameterSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final colors = seriesColors(vm.selected);

    return Card(
      child: ExpansionTile(
        initiallyExpanded: MediaQuery.sizeOf(context).width >= 900,
        leading: const Icon(Icons.checklist),
        title: Text('Parameter grafik (${vm.selected.length} dipilih)'),
        subtitle: const Text('Centang parameter untuk dibandingkan, mis. pH Raw vs pH Final'),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: vm.selected.isEmpty ? null : vm.clearParams,
              child: const Text('Kosongkan'),
            ),
          ),
          for (final group in WaterGroup.all)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 110,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(group,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ),
                  Expanded(
                    child: Wrap(
                      children: [
                        for (final p in parametersOfGroup(group))
                          _CheckItem(
                            label: p.label,
                            value: vm.selected.contains(p.key),
                            color: colors[p.key],
                            onChanged: (v) => vm.toggleParam(p.key, v),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  const _CheckItem({
    required this.label,
    required this.value,
    required this.onChanged,
    this.color,
  });

  final String label;
  final bool value;
  final Color? color;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.only(right: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Checkbox(
              value: value,
              activeColor: color,
              onChanged: (v) => onChanged(v ?? false),
            ),
            Text(label),
          ],
        ),
      ),
    );
  }
}
