import 'package:flutter/material.dart';
import 'package:news_pulse/data/datasource/news_remote_data_source.dart';
import 'package:news_pulse/data/repositories/news_repository_impl.dart';
import 'package:news_pulse/domain/usecases/get_news.dart';
import 'package:news_pulse/presentation/providers/news_provider.dart';
import 'package:news_pulse/presentation/screens/home_screen.dart';
import 'package:provider/provider.dart';
void main() {
  final remoteDataSource = NewsRemoteDataSource();

  final repository = NewsRepositoryImpl(remoteDataSource: remoteDataSource);

  final getNews = GetNews(repository: repository);

  runApp(
    ChangeNotifierProvider(create: (_) => NewsProvider(
      getNews: getNews
    ),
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


