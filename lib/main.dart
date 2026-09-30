import 'package:flutter/material.dart';
import 'package:news_pulse/core/di/injection_container.dart';
import 'package:news_pulse/presentation/providers/news_provider.dart';
import 'package:news_pulse/presentation/screens/home_screen.dart';
import 'package:provider/provider.dart';
void main() {

  setupDependencies();

  runApp(
    ChangeNotifierProvider(create: (_) => getIt<NewsProvider>(),
    child: const NewsPulseApp(),)
  );
}

// ============================================================
// APP
// ============================================================

class NewsPulseApp extends StatelessWidget {
  const NewsPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'NewsPulse',
        home: const HomeScreen());
  }
}


