import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/i18n/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/poultry_repository.dart';
import 'presentation/providers/app_state.dart';
import 'presentation/providers/auth_state.dart';
import 'presentation/screens/about/about_screen.dart';
import 'presentation/screens/auth/login_screen.dart';
import 'presentation/screens/farms/farms_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VakaliyaPoultryApp());
}

class VakaliyaPoultryApp extends StatelessWidget {
  const VakaliyaPoultryApp({super.key, this.authState});

  /// Lets tests supply an AuthState with a fake server.
  final AuthState? authState;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()..init()),
        ChangeNotifierProvider(create: (_) => (authState ?? AuthState())..init()),
      ],
      child: Consumer2<LocaleProvider, AuthState>(
        builder: (context, locale, auth, _) {
          if (!locale.ready || !auth.ready) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              home: const Scaffold(body: Center(child: CircularProgressIndicator())),
            );
          }
          if (!auth.loggedIn) {
            return MaterialApp(
              title: locale.t('app_name'),
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              locale: Locale(locale.code),
              home: const LoginScreen(),
            );
          }
          // A fresh AppState per logged-in user: nothing from a previous account stays in memory.
          return ChangeNotifierProvider(
            key: ValueKey(auth.user!.userId),
            create: (_) => AppState(PoultryRepository(auth.api))..init(),
            child: MaterialApp(
              title: locale.t('app_name'),
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              locale: Locale(locale.code),
              home: const FarmsScreen(),
              routes: {
                '/about': (_) => const AboutScreen(),
              },
            ),
          );
        },
      ),
    );
  }
}
