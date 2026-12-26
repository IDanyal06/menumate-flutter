import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/theme_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

// Entry point: every Flutter app starts from main().
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MenuMateApp());
}

// Root widget of the MenuMate app.
class MenuMateApp extends StatelessWidget {
  const MenuMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    // MultiProvider shares our app data (menu, cart, theme) with all screens.
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => MenuProvider()..loadMenu()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
      ],
      // Consumer rebuilds MaterialApp whenever dark/light mode changes.
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp.router(
            title: 'MenuMate',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: themeProvider.themeMode,
            routerConfig: appRouter, // go_router handles screen navigation.
          );
        },
      ),
    );
  }
}
