import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/parameters.dart';
import '../../core/utils/formatters.dart';
import '../../viewmodels/lab_input_viewmodel.dart';
import '../widgets/decimal_field.dart';

/// Form input data lab.
/// Dipakai juga untuk mode edit (admin) melalui [LabInputView.editPage].
class LabInputView extends StatefulWidget {
  const LabInputView({super.key});

  /// Halaman edit lengkap dengan AppBar (dibuka dari menu Data)
  static Widget editPage() => Scaffold(
        appBar: AppBar(title: const Text('Edit Data Lab')),
        body: const LabInputView(),
      );

  @override
  State<LabInputView> createState() => _LabInputViewState();
}

class _LabInputViewState extends State<LabInputView> {
  final _formKey = GlobalKey<FormState>();

  Future<void> _submit(LabInputViewModel vm) async {
    final messenger = ScaffoldMessenger.of(context);
    if (!_formKey.currentState!.validate()) {
      messenger.showSnackBar(const SnackBar(
          content: Text('Periksa kembali nilai yang berwarna merah (di luar range)')));
      return;
    }
    final ok = await vm.submit();
    if (!mounted) return;
    if (ok) {
      if (vm.isEdit) {
        Navigator.of(context).pop(true);
        return;
      }
      _formKey.currentState!.reset();
      messenger.showSnackBar(SnackBar(
        content: Text(
            'Data tersimpan · ${vm.shift.label} · ${Fmt.apiTime(vm.now)}'),
        backgroundColor: Colors.green.shade700,
      ));
    } else if (vm.error != null) {
      messenger.showSnackBar(SnackBar(
        content: Text(vm.error!),
        backgroundColor: Theme.of(context).colorScheme.error,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<LabInputViewModel>();

    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1000),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _ShiftHeader(vm: vm),
                  const SizedBox(height: 16),
                  for (final group in WaterGroup.all) ...[
                    _GroupCard(group: group, vm: vm),
                    const SizedBox(height: 12),
                  ],
                  TextFormField(
                    controller: vm.notesController,
                    maxLines: 2,
                    maxLength: 1000,
                    decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: vm.isSubmitting ? null : () => _submit(vm),
                    style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                    icon: vm.isSubmitting
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2.5))
                        : const Icon(Icons.save),
                    label: Text(vm.isEdit ? 'Simpan Perubahan' : 'Simpan Data'),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menampilkan tanggal, jam & shift otomatis dari perangkat
class _ShiftHeader extends StatelessWidget {
  const _ShiftHeader({required this.vm});
  final LabInputViewModel vm;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dateText = vm.isEdit
        ? '${Fmt.longDate(DateTime.parse(vm.existing!.localDate))} · ${vm.existing!.localTime}'
        : '${Fmt.longDate(vm.now)} · ${Fmt.apiTime(vm.now)}';

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(Icons.schedule, size: 36, color: scheme.onPrimaryContainer),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${vm.shift.label} (${vm.shift.hours})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold, color: scheme.onPrimaryContainer)),
                  Text(dateText, style: TextStyle(color: scheme.onPrimaryContainer)),
                  const SizedBox(height: 4),
                  Text(
                    vm.isEdit
                        ? 'Waktu & shift data asli tidak diubah'
                        : 'Tanggal, jam & shift otomatis dari jam perangkat saat tombol simpan ditekan',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GroupCard extends StatelessWidget {
  const _GroupCard({required this.group, required this.vm});
  final String group;
  final LabInputViewModel vm;

  @override
  Widget build(BuildContext context) {
    final params = parametersOfGroup(group);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(group,
                style: Theme.of(context)
                    .textTheme
                    .titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            LayoutBuilder(builder: (context, c) {
              // 2 kolom di HP, hingga 5 kolom di layar lebar
              final cols = (c.maxWidth / 180).floor().clamp(2, 5);
              final w = (c.maxWidth - (cols - 1) * 12) / cols;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final p in params)
                    SizedBox(
                      width: w,
                      child: DecimalField(
                        parameter: p,
                        controller: vm.controllers[p.key]!,
                        serverError: vm.serverErrorFor(p.key),
                        onChanged: (_) => vm.clearServerError(p.key),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}
