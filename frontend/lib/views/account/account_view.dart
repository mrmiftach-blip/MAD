import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/models/account_model.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import 'account_dialogs.dart';

/// Menu Akun (khusus Super User).
class AccountView extends StatelessWidget {
  const AccountView({super.key});

  Future<void> _openForm(BuildContext context, {AccountModel? account, bool isSelf = false}) async {
    final vm = context.read<AccountViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => AccountFormDialog(vm: vm, account: account, isSelf: isSelf),
    );
    if (saved == true) {
      messenger.showSnackBar(
          SnackBar(content: Text(account == null ? 'Akun ditambahkan' : 'Perubahan disimpan')));
    }
  }

  Future<void> _openPassword(BuildContext context, AccountModel account, bool isSelf) async {
    final vm = context.read<AccountViewModel>();
    final auth = context.read<AuthViewModel>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => PasswordDialog(vm: vm, account: account, isSelf: isSelf),
    );
    if (saved != true) return;
    messenger.showSnackBar(SnackBar(content: Text('Password ${account.name} sudah diganti')));
    if (isSelf) await auth.logout(); // token lama sudah tidak berlaku
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AccountViewModel>();
    final myId = context.watch<AuthViewModel>().user?.id;
    final items = vm.items;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: vm.search,
                  decoration: const InputDecoration(
                    labelText: 'Cari nama atau email',
                    prefixIcon: Icon(Icons.search),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              FilledButton.icon(
                icon: const Icon(Icons.person_add),
                label: const Text('Tambah'),
                onPressed: () => _openForm(context),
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
            child: items.isEmpty && !vm.isLoading && vm.error == null
                ? ListView(children: const [
                    SizedBox(height: 120),
                    Center(child: Text('Akun tidak ditemukan')),
                  ])
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, i) {
                      final account = items[i];
                      final isSelf = account.id == myId;
                      return _AccountCard(
                        account: account,
                        isSelf: isSelf,
                        onEdit: () => _openForm(context, account: account, isSelf: isSelf),
                        onPassword: () => _openPassword(context, account, isSelf),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }
}

class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.account,
    required this.isSelf,
    required this.onEdit,
    required this.onPassword,
  });

  final AccountModel account;
  final bool isSelf;
  final VoidCallback onEdit;
  final VoidCallback onPassword;

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).disabledColor;
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.only(left: 16, right: 4),
        title: Text(
          '${account.name}${isSelf ? ' (Anda)' : ''}',
          style: account.isActive ? null : TextStyle(color: muted),
        ),
        subtitle: Text(
          '${account.email}\n${account.role.label}${account.isActive ? '' : ' · Nonaktif'}',
          style: account.isActive ? null : TextStyle(color: muted),
        ),
        isThreeLine: true,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(tooltip: 'Ubah akun', icon: const Icon(Icons.edit), onPressed: onEdit),
            IconButton(
                tooltip: 'Ganti password', icon: const Icon(Icons.key), onPressed: onPassword),
          ],
        ),
      ),
    );
  }
}
