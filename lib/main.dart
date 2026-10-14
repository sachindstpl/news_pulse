import 'package:flutter/material.dart';
import 'package:news_pulse/core/app_theme.dart';
import 'package:news_pulse/core/di/injection_container.dart';
import 'package:news_pulse/presentation/providers/favorites_provider.dart';
import 'package:news_pulse/presentation/providers/news_provider.dart';
import 'package:news_pulse/presentation/providers/theme_provider.dart';
import 'package:news_pulse/presentation/screens/home_screen.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  setupDependencies();

  final themeProvider = getIt<ThemeProvider>();
  await themeProvider.loadTheme();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => getIt<FavoritesProvider>()),
        ChangeNotifierProvider(create: (_) => getIt<NewsProvider>()),
        ChangeNotifierProvider.value(value: themeProvider),
      ],
      child: const NewsPulseApp(),
    ),
  );
}

// ============================================================
// APP
// ============================================================

class NewsPulseApp extends StatelessWidget {
  const NewsPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(builder: (context, themeProvider, child) {
      return MaterialApp(
        title: 'NewsPulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: themeProvider.themeMode,
        home: const HomeScreen(),
      );
    });
  }
}
