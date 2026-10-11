import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:news_pulse/core/utils/async_utils.dart';
import 'package:news_pulse/data/models/news_user_model.dart';

class NewsUsersRemoteDataSource {
  static const String apiUrl = 'https://jsonplaceholder.typicode.com/users';

  Future<List<NewsUserModel>> fetchUsers() async {
    final response = await AsyncUtils.withTimeout(
      http.get(Uri.parse(apiUrl)),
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
        .take(9)
        .map((json) => NewsUserModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}
