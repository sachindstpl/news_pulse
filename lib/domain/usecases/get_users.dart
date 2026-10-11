import 'package:news_pulse/domain/entities/news_user.dart';
import 'package:news_pulse/domain/repositories/news_repository.dart';

class GetUsers {
  final NewsRepository repository;

  GetUsers({
    required this.repository
});

  Future<List<NewsUser>> call() {
    return repository.getUsers();
  }
}