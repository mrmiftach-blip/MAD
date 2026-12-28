import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/config/app_config.dart';
import '../../data/models/user_model.dart';
import '../../data/repositories/account_repository.dart';
import '../../data/repositories/lab_data_repository.dart';
import '../../data/repositories/report_repository.dart';
import '../../viewmodels/account_viewmodel.dart';
import '../../viewmodels/auth_viewmodel.dart';
import '../../viewmodels/data_list_viewmodel.dart';
import '../../viewmodels/lab_input_viewmodel.dart';
import '../../viewmodels/report_viewmodel.dart';
import '../account/account_view.dart';
import '../data_list/data_list_view.dart';
import '../input/lab_input_view.dart';
import '../report/report_view.dart';

class _Tab {
  final String label;
  final IconData icon;
  final Widget Function() builder;
  const _Tab(this.label, this.icon, this.builder);
}

/// Halaman utama. Menu disesuaikan dengan role:
///   superuser : Laporan, Input, Data (edit/hapus), Akun
///   admin  : Laporan, Input, Data (edit/hapus)
///   user   : Input, Laporan
///   viewer : Laporan
class HomeView extends StatefulWidget {
  const HomeView({super.key, required this.user});
  final UserModel user;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _index = 0;
  late final List<_Tab> _tabs;
  late final List<Widget> _pages; // dibuat sekali agar state tiap tab terjaga

  @override
  void initState() {
    super.initState();
    final role = widget.user.role;

    Widget input() => ChangeNotifierProvider(
          create: (c) => LabInputViewModel(c.read<LabDataRepository>()),
          child: const LabInputView(),
        );
    Widget report() => ChangeNotifierProvider(
          create: (c) => ReportViewModel(c.read<ReportRepository>())..load(),
          child: const ReportView(),
        );
    Widget data() => ChangeNotifierProvider(
          create: (c) => DataListViewModel(c.read<LabDataRepository>())..load(),
          child: const DataListView(),
        );

    Widget account() => ChangeNotifierProvider(
          create: (c) => AccountViewModel(c.read<AccountRepository>())..load(),
          child: const AccountView(),
        );

    _tabs = switch (role) {
      UserRole.superuser || UserRole.admin => [
          _Tab('Laporan', Icons.insights, report),
          _Tab('Input', Icons.edit_note, input),
          _Tab('Data', Icons.table_rows_outlined, data),
          if (role.canManageAccounts) _Tab('Akun', Icons.manage_accounts, account),
        ],
      UserRole.user => [
          _Tab('Input', Icons.edit_note, input),
          _Tab('Laporan', Icons.insights, report),
        ],
      UserRole.viewer => [_Tab('Laporan', Icons.insights, report)],
    };
    _pages = [for (final t in _tabs) t.builder()];
  }

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari aplikasi?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Batal')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Keluar')),
        ],
      ),
    );
    if (ok == true && mounted) context.read<AuthViewModel>().logout();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    final pages = IndexedStack(index: _index, children: _pages);

    return Scaffold(
      appBar: AppBar(
        title: Text(wide
            ? '${AppConfig.appName} · ${_tabs[_index].label}'
            : _tabs[_index].label),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Chip(
              avatar: const Icon(Icons.person, size: 18),
              label: Text(wide
                  ? '${widget.user.name} (${widget.user.role.label})'
                  : widget.user.role.label),
            ),
          ),
          IconButton(
            tooltip: 'Keluar',
            icon: const Icon(Icons.logout),
            onPressed: _confirmLogout,
          ),
        ],
      ),
      body: wide && _tabs.length > 1
          ? Row(children: [
              NavigationRail(
                selectedIndex: _index,
                onDestinationSelected: (i) => setState(() => _index = i),
                labelType: NavigationRailLabelType.all,
                destinations: [
                  for (final t in _tabs)
                    NavigationRailDestination(icon: Icon(t.icon), label: Text(t.label)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(child: pages),
            ])
          : pages,
      bottomNavigationBar: !wide && _tabs.length > 1
          ? NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              destinations: [
                for (final t in _tabs)
                  NavigationDestination(icon: Icon(t.icon), label: t.label),
              ],
            )
          : null,
    );
  }
}
