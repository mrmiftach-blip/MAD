import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/utils/shift_helper.dart';
import '../../../data/models/report_model.dart';
import '../../../viewmodels/report_viewmodel.dart';

/// Filter laporan: durasi (Jam/Shift/Hari/Bulan), rentang tanggal, shift.
class ReportFilterBar extends StatelessWidget {
  const ReportFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final rangeText = vm.from == vm.to
        ? Fmt.shortDate(vm.from)
        : '${Fmt.shortDate(vm.from)} - ${Fmt.shortDate(vm.to)}';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<ReportGroupBy>(
              segments: [
                for (final g in ReportGroupBy.values)
                  ButtonSegment(value: g, label: Text(g.label)),
              ],
              selected: {vm.groupBy},
              showSelectedIcon: false,
              onSelectionChanged: (s) => vm.setGroupBy(s.first),
            ),
            OutlinedButton.icon(
              icon: const Icon(Icons.date_range),
              label: Text(rangeText),
              onPressed: () async {
                final picked = await showDateRangePicker(
                  context: context,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 1)),
                  initialDateRange: DateTimeRange(start: vm.from, end: vm.to),
                  helpText: 'Pilih rentang tanggal',
                );
                if (picked != null) vm.setRange(picked.start, picked.end);
              },
            ),
            DropdownButton<WorkShift?>(
              value: vm.shift,
              hint: const Text('Semua shift'),
              items: [
                const DropdownMenuItem(value: null, child: Text('Semua shift')),
                for (final s in WorkShift.values)
                  DropdownMenuItem(value: s, child: Text('${s.label} (${s.hours})')),
              ],
              onChanged: vm.setShift,
            ),
            IconButton(
              tooltip: 'Muat ulang',
              icon: const Icon(Icons.refresh),
              onPressed: vm.isLoading ? null : vm.load,
            ),
          ],
        ),
      ),
    );
  }
}
