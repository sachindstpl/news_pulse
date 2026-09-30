import 'package:flutter/material.dart';
import 'package:news_pulse/domain/entities/news_article.dart';

class ArticleDetailScreen extends StatefulWidget {
  final NewsArticle article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool isFavourite = false;

  void toggleFavourite() {
    setState(() {
      isFavourite = !isFavourite;
    });
  }

  void shareClicked() {
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('This news is shared')));
  }

  void closeScreen() {
    Navigator.pop(context, isFavourite);
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Article Details'),
        actions: [
          IconButton(
            onPressed: toggleFavourite,
            icon: Icon(isFavourite ? Icons.favorite : Icons.favorite_border),
          ),

          IconButton(onPressed: shareClicked, icon: Icon(Icons.share)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.article, size: 80),
            ),
            const SizedBox(height: 24),
            Text(
              article.category.name,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade700),
            ),

            const SizedBox(height: 8),

            Text(
              article.title,
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 16),

            Text(
              article.description,
              style: const TextStyle(fontSize: 18, height: 1.5),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: closeScreen,
                child: const Text('Back to News'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}