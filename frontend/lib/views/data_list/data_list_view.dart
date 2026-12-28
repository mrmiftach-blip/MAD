import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/parameters.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/shift_helper.dart';
import '../../data/models/lab_data_model.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/lab_data_repository.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/data_list_viewmodel.dart';
import '../../viewmodels/lab_input_viewmodel.dart';
import '../input/lab_input_view.dart';

/// Daftar data per tanggal. Admin dapat edit & hapus.
class DataListView extends StatelessWidget {
  const DataListView({super.key});

  Future<void> _edit(BuildContext context, LabDataModel item) async {
    final vm = context.read<DataListViewModel>();
    final repo = context.read<LabDataRepository>();
    final saved = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => ChangeNotifierProvider(
        create: (_) => LabInputViewModel(repo, existing: item),
        child: LabInputView.editPage(),
      ),
    ));
    if (saved == true) {
      vm.load();
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Perubahan disimpan')));
      }
    }
  }

  Future<void> _delete(BuildContext context, LabDataModel item) async {
    final vm = context.read<DataListViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus data?'),
        content: Text('Data ${item.localDate} jam ${item.localTime} akan dihapus permanen.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(c).colorScheme.error),
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final err = await vm.delete(item.id!);
    messenger.showSnackBar(SnackBar(content: Text(err ?? 'Data dihapus')));
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<DataListViewModel>();
    final role = context.watch<AuthViewModel>().user?.role ?? UserRole.viewer;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today),
                label: Text(Fmt.longDate(vm.date)),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 1)),
                    initialDate: vm.date,
                  );
                  if (d != null) vm.setDate(d);
                },
              ),
              DropdownButton<WorkShift?>(
                value: vm.shift,
                items: [
                  const DropdownMenuItem(value: null, child: Text('Semua shift')),
                  for (final s in WorkShift.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: vm.setShift,
              ),
            ],
          ),
        ),
        if (vm.isLoading) const LinearProgressIndicator(),
        if (vm.error != null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(vm.error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: vm.load,
            child: vm.items.isEmpty && !vm.isLoading
                ? ListView(children: const [
                    SizedBox(height: 120),
                    Center(child: Text('Belum ada data pada tanggal ini')),
                  ])
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: vm.items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) => _DataCard(
                      item: vm.items[i],
                      onEdit: role.canEdit ? () => _edit(context, vm.items[i]) : null,
                      onDelete: role.canDelete ? () => _delete(context, vm.items[i]) : null,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _DataCard extends StatelessWidget {
  const _DataCard({required this.item, this.onEdit, this.onDelete});
  final LabDataModel item;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final filled = kParameters.where((p) => item.values[p.key] != null).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 8, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(item.localTime,
                    style: Theme.of(context).textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(width: 12),
                Chip(label: Text(item.shift.label), visualDensity: VisualDensity.compact),
                const Spacer(),
                if (onEdit != null)
                  IconButton(tooltip: 'Edit', icon: const Icon(Icons.edit), onPressed: onEdit),
                if (onDelete != null)
                  IconButton(
                    tooltip: 'Hapus',
                    icon: Icon(Icons.delete, color: Theme.of(context).colorScheme.error),
                    onPressed: onDelete,
                  ),
              ],
            ),
            Text('Input oleh ${item.createdByName ?? '-'}'
                '${item.updatedByName != null ? ' · diedit ${item.updatedByName}' : ''}',
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in filled)
                  Chip(
                    visualDensity: VisualDensity.compact,
                    label: Text('${p.shortLabel}: ${Fmt.num2(item.values[p.key])}'),
                  ),
              ],
            ),
            if (item.notes != null) ...[
              const SizedBox(height: 6),
              Text('Catatan: ${item.notes}', style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}
