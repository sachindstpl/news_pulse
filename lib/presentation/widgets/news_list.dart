import 'package:flutter/cupertino.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/presentation/widgets/news_card.dart';

class NewsList extends StatelessWidget {
  final List<NewsArticle> newsArticles;
  final ValueChanged<NewsArticle> onArticleTap;

  const NewsList({
    super.key,
    required this.newsArticles,
    required this.onArticleTap,
  });

  @override
  Widget build(BuildContext context) {
    if (newsArticles.isEmpty) {
      return const Center(
        child: Text('No News Found', style: TextStyle(fontSize: 16)),
      );
    }

    return ListView.builder(
      itemCount: newsArticles.length,
      itemBuilder: (context, index) {
        final article = newsArticles[index];
        return NewsCard(
          newsArticle: article,
          onTap: () {
            onArticleTap(article);
          },
        );
      },
    );
  }
}