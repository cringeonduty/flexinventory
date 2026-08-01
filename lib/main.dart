import 'package:flutter/material.dart';
import 'screens/root_screen.dart';
import 'theme/app_theme.dart';
import 'services/notification_service.dart';
import 'services/inventory_store.dart';
import 'services/app_settings.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await NotificationService.instance.init();
  await AppSettings.instance.hydrate();
  await InventoryStore.instance.hydrate();
  runApp(const InventoryApp());
}

class InventoryApp extends StatefulWidget {
  const InventoryApp({super.key});

  @override
  State<InventoryApp> createState() => _InventoryAppState();
}

class _InventoryAppState extends State<InventoryApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppSettings.instance.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    AppSettings.instance.removeListener(_onSettingsChanged);
    super.dispose();
  }

  void _onSettingsChanged() => setState(() {});

  @override
  void didChangePlatformBrightness() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final mode = AppSettings.instance.themeMode;
    final systemIsDark = View.of(context).platformDispatcher.platformBrightness == Brightness.dark;
    AppColors.isDark = switch (mode) {
      ThemeMode.system => systemIsDark,
      ThemeMode.light => false,
      ThemeMode.dark => true,
    };

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FlexInventory',
      theme: AppTheme.current,
      home: const RootScreen(),
    );
  }
}
