import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'features/auth/app_lock_gate.dart';
import 'features/dashboard/dashboard_screen.dart';
import 'models/profile_settings.dart';
import 'services/entitlement_service.dart';
import 'state/app_store.dart';
import 'utils/app_colors.dart';
import 'utils/app_notice.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(_systemUiOverlayStyle(Brightness.light));

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppStore()),
        ChangeNotifierProvider(
          create: (_) => EntitlementService()..initialize(),
        ),
      ],
      child: const CuentasDeBolsilloApp(),
    ),
  );
}

class CuentasDeBolsilloApp extends StatelessWidget {
  const CuentasDeBolsilloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppStore>(
      builder: (context, store, _) {
        return MaterialApp(
          navigatorKey: appNavigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'CBD',
          theme: _buildTheme(Brightness.light),
          darkTheme: _buildTheme(Brightness.dark),
          themeMode: _themeModeFromProfile(store.profile.themeMode),
          builder: (context, child) {
            final brightness = Theme.of(context).brightness;
            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: _systemUiOverlayStyle(brightness),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: Consumer<AppStore>(
            builder: (context, store, _) {
              if (!store.isInitialized) {
                return const _BootstrapScreen();
              }

              return const AppLockGate(child: DashboardScreen());
            },
          ),
        );
      },
    );
  }

  ThemeMode _themeModeFromProfile(String value) {
    if (value == ProfileSettings.themeLight) return ThemeMode.light;
    if (value == ProfileSettings.themeDark) return ThemeMode.dark;
    return ThemeMode.system;
  }

  ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final panel = isDark ? CdbColors.darkPanel : CdbColors.panel;
    final field = isDark ? CdbColors.darkField : CdbColors.field;
    final line = isDark ? CdbColors.darkLine : CdbColors.line;
    final textStrong = isDark ? CdbColors.darkTextStrong : CdbColors.textStrong;
    final textMuted = isDark ? CdbColors.darkTextMuted : CdbColors.textMuted;

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: CdbColors.brand,
        brightness: brightness,
        surface: panel,
      ),
      scaffoldBackgroundColor: isDark ? CdbColors.darkPage : CdbColors.page,
      cardTheme: CardThemeData(
        color: panel,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      dividerTheme: DividerThemeData(color: line, thickness: 1, space: 1),
      appBarTheme: const AppBarTheme(
        backgroundColor: CdbColors.violetDark,
        foregroundColor: CdbColors.white,
        elevation: 0,
        centerTitle: false,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: CdbColors.white),
        titleTextStyle: TextStyle(
          color: CdbColors.white,
          fontSize: 20,
          fontWeight: FontWeight.w900,
        ),
      ),
      textTheme: ThemeData(
        brightness: brightness,
      ).textTheme.apply(bodyColor: textStrong, displayColor: textStrong),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: CdbColors.brand,
          foregroundColor: CdbColors.white,
          disabledBackgroundColor: isDark
              ? CdbColors.darkField
              : CdbColors.subtlePurple,
          disabledForegroundColor: isDark
              ? CdbColors.darkTextMuted
              : CdbColors.brandIntense,
          minimumSize: const Size(0, 46),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: field,
        labelStyle: TextStyle(color: textMuted),
        hintStyle: TextStyle(color: textMuted),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: CdbColors.brand, width: 1.4),
        ),
      ),
    );
  }
}

SystemUiOverlayStyle _systemUiOverlayStyle(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  return SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarDividerColor: Colors.transparent,
    statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
    statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
    systemNavigationBarIconBrightness: isDark
        ? Brightness.light
        : Brightness.dark,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarContrastEnforced: false,
  );
}

class _BootstrapScreen extends StatelessWidget {
  const _BootstrapScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
