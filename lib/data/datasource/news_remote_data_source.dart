import 'dart:convert';

import 'package:news_pulse/core/utils/async_utils.dart';
import 'package:news_pulse/data/models/news_article_model.dart';
import 'package:http/http.dart' as http;

class NewsRemoteDataSource {
  static const String apiUrl =
      'https://jsonplaceholder.typicode.com/posts';

  Future<List<NewsArticleModel>> fetchNews() async {
    final response = await AsyncUtils.withTimeout(
      http.get(
        Uri.parse(apiUrl)
      ),
      timeout: const Duration(seconds: 10),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load news. '
            'Status code: ${response.statusCode}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList
        .take(20)
        .map(
          (json) => NewsArticleModel.fromJson(
        json as Map<String, dynamic>,
      ),
    )
        .toList();
  }
}