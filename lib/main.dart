import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/i18n/locale_provider.dart';
import 'core/theme/app_theme.dart';
import 'data/repositories/poultry_repository.dart';
import 'presentation/providers/app_state.dart';
import 'presentation/screens/about/about_screen.dart';
import 'presentation/screens/farms/farms_screen.dart';
import 'presentation/screens/settings/settings_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VakaliyaPoultryApp());
}

class VakaliyaPoultryApp extends StatelessWidget {
  const VakaliyaPoultryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleProvider()..init()),
        ChangeNotifierProvider(
          create: (_) => AppState(PoultryRepository())..init(),
        ),
      ],
      child: Consumer<LocaleProvider>(
        builder: (context, locale, _) {
          if (!locale.ready) {
            return MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.light,
              home: const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              ),
            );
          }
          return MaterialApp(
            title: locale.t('app_name'),
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            locale: Locale(locale.code),
            home: const FarmsScreen(),
            routes: {
              '/settings': (_) => const SettingsScreen(),
              '/about': (_) => const AboutScreen(),
            },
          );
        },
      ),
    );
  }
}
