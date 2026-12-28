import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/parameters.dart';
import '../../core/utils/formatters.dart';
import '../../viewmodels/report_viewmodel.dart';
import 'widgets/combined_line_chart.dart';
import 'widgets/parameter_selector.dart';
import 'widgets/report_filter_bar.dart';
import 'widgets/series_colors.dart';

/// Dashboard laporan: filter, pilihan parameter, grafik gabungan, tabel.
class ReportView extends StatelessWidget {
  const ReportView({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ReportViewModel>();
    final colors = seriesColors(vm.selected);

    return RefreshIndicator(
      onRefresh: vm.load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const ReportFilterBar(),
          const SizedBox(height: 12),
          const ParameterSelector(),
          const SizedBox(height: 12),
          if (vm.isLoading) const LinearProgressIndicator(),
          if (vm.error != null)
            Card(
              color: Theme.of(context).colorScheme.errorContainer,
              child: ListTile(
                leading: const Icon(Icons.error_outline),
                title: Text(vm.error!),
                trailing: TextButton(onPressed: vm.load, child: const Text('Coba lagi')),
              ),
            ),
          _ChartCard(vm: vm, colors: colors),
          const SizedBox(height: 12),
          if (vm.result != null && vm.result!.points.isNotEmpty && colors.isNotEmpty)
            _SummaryTable(vm: vm, colors: colors),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  const _ChartCard({required this.vm, required this.colors});
  final ReportViewModel vm;
  final Map<String, Color> colors;

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (colors.isEmpty) {
      body = const _Empty('Centang minimal satu parameter untuk menampilkan grafik');
    } else if (vm.result == null) {
      body = const SizedBox.shrink();
    } else if (vm.chartPoints.isEmpty) {
      body = const _Empty('Tidak ada data untuk filter ini');
    } else {
      body = CombinedLineChart(
        points: vm.chartPoints,
        groupBy: vm.groupBy,
        colors: colors,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 16, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 12),
              child: Text('Grafik rata-rata per ${vm.groupBy.label.toLowerCase()}',
                  style: Theme.of(context).textTheme.titleMedium),
            ),
            SizedBox(height: 320, child: body),
            const SizedBox(height: 12),
            // Legend
            Wrap(
              spacing: 16,
              runSpacing: 6,
              children: [
                for (final e in colors.entries)
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    Container(width: 16, height: 3, color: e.value),
                    const SizedBox(width: 6),
                    Text(kParameterMap[e.key]!.fullLabel,
                        style: Theme.of(context).textTheme.bodySmall),
                  ]),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
        child: Text(text,
            textAlign: TextAlign.center,
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
      );
}

class _SummaryTable extends StatelessWidget {
  const _SummaryTable({required this.vm, required this.colors});
  final ReportViewModel vm;
  final Map<String, Color> colors;

  @override
  Widget build(BuildContext context) {
    final keys = colors.keys.toList();
    return Card(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: DataTable(
          headingRowHeight: 44,
          columns: [
            DataColumn(label: Text(vm.groupBy.label)),
            const DataColumn(label: Text('Sampel'), numeric: true),
            for (final k in keys)
              DataColumn(
                numeric: true,
                label: Text(kParameterMap[k]!.shortLabel,
                    style: TextStyle(color: colors[k], fontWeight: FontWeight.bold)),
              ),
          ],
          rows: [
            for (final p in vm.result!.points)
              DataRow(cells: [
                DataCell(Text(p.label)),
                DataCell(Text('${p.samples}')),
                for (final k in keys) DataCell(Text(Fmt.num2(p.values[k]))),
              ]),
          ],
        ),
      ),
    );
  }
}
