import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'core/widgets/section_header.dart';
import 'data/models.dart';
import 'features/splash/splash_screen.dart';
import 'state/app_store.dart';

class RobotItApp extends StatelessWidget {
  const RobotItApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStore>(
      builder: (context, store, _) {
        final themeMode = switch (store.themeMode) {
          AppThemeMode.dark => ThemeMode.dark,
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.system => ThemeMode.system,
        };

        return MaterialApp(
          title: 'ROBOT IT',
          debugShowCheckedModeBanner: false,
          locale: Locale(store.language.code),
          supportedLocales: const [Locale('ar'), Locale('en')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          themeMode: themeMode,
          theme: AppTheme.light(highContrast: store.highContrast),
          darkTheme: AppTheme.dark(highContrast: store.highContrast),
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return AppLanguageContext(
              language: store.language,
              child: MediaQuery(
                data: media.copyWith(
                  textScaler: TextScaler.linear(store.fontScale),
                ),
                child: child ?? const SizedBox.shrink(),
              ),
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}
