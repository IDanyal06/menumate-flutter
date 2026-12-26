import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/cart_provider.dart';
import 'providers/menu_provider.dart';
import 'providers/theme_provider.dart';
import 'router/app_router.dart';
import 'theme/app_theme.dart';

// Every Flutter app starts running from main().
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MenuMateApp());
}

// Root widget of the MenuMate app.
class MenuMateApp extends StatelessWidget {
  const MenuMateApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Create providers here so all screens can share data.
    final menuProvider = MenuProvider();
    final cartProvider = CartProvider();
    final themeProvider = ThemeProvider();

    // Load saved theme right away.
    themeProvider.loadTheme();

    // Load menu JSON first, then restore the saved cart from the phone.
    menuProvider.loadMenu().then((_) {
      cartProvider.loadSavedCart(menuProvider.items);
    });

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: menuProvider),
        ChangeNotifierProvider.value(value: cartProvider),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      // Consumer rebuilds the app when light/dark mode changes.
      child: Consumer<ThemeProvider>(
        builder: (context, theme, _) {
          return MaterialApp.router(
            title: 'MenuMate',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme(),
            darkTheme: AppTheme.darkTheme(),
            themeMode: theme.themeMode,
            routerConfig: appRouter, // Handles moving between screens.
          );
        },
      ),
    );
  }
}
