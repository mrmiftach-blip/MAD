import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/config/app_config.dart';
import 'core/network/api_client.dart';
import 'core/theme/app_theme.dart';
import 'data/local/token_storage.dart';
import 'data/repositories/account_repository.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/lab_data_repository.dart';
import 'data/repositories/report_repository.dart';
import 'viewmodels/auth_viewmodel.dart';
import 'views/home/home_view.dart';
import 'views/login/login_view.dart';

/// Root aplikasi: menyiapkan dependency (Model/Repository) dan ViewModel global.
class LabTrackApp extends StatelessWidget {
  const LabTrackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiClient>(create: (_) => ApiClient()),
        Provider<AuthRepository>(
          create: (c) => AuthRepository(c.read<ApiClient>(), TokenStorage()),
        ),
        Provider<LabDataRepository>(create: (c) => LabDataRepository(c.read<ApiClient>())),
        Provider<ReportRepository>(create: (c) => ReportRepository(c.read<ApiClient>())),
        Provider<AccountRepository>(create: (c) => AccountRepository(c.read<ApiClient>())),
        ChangeNotifierProvider<AuthViewModel>(
          create: (c) {
            final vm = AuthViewModel(c.read<AuthRepository>());
            // Token kedaluwarsa -> otomatis kembali ke halaman login
            c.read<ApiClient>().onUnauthorized = () => vm.logout(expired: true);
            vm.init();
            return vm;
          },
        ),
      ],
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID'), Locale('en', 'US')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const _AuthGate(),
      ),
    );
  }
}

class _AuthGate extends StatelessWidget {
  const _AuthGate();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthViewModel>();
    switch (auth.status) {
      case AuthStatus.unknown:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      case AuthStatus.unauthenticated:
        return const LoginView();
      case AuthStatus.authenticated:
        return HomeView(key: ValueKey(auth.user!.id), user: auth.user!);
    }
  }
}
