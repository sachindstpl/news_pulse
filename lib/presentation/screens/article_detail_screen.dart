import 'package:flutter/material.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/presentation/providers/favorites_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

class ArticleDetailScreen extends StatefulWidget {
  final NewsArticle article;

  const ArticleDetailScreen({super.key, required this.article});

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool? _isFavorite;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    try {
      final isFavorite = await context.read<FavoritesProvider>().isFavourite(
        widget.article.id,
      );

      if (!mounted) return;

      setState(() {
        _isFavorite = isFavorite;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isFavorite = false;
      });
    }
  }

  Future<void> toggleFavorite() async {
    try {
      await context.read<FavoritesProvider>().toggleFavorite(widget.article);
      if (!mounted) return;
      final isFavorite = await context.read<FavoritesProvider>().isFavourite(
        widget.article.id,
      );

      if (!mounted) return;

      setState(() {
        _isFavorite = isFavorite;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isFavorite ? 'Added to favorites' : 'Removed from favorites',
          ),
        ),
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update favorite')),
      );
    }
  }

  void closeScreen() {
    Navigator.pop(context, _isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Article Details'),
        actions: [
          IconButton(
            onPressed: toggleFavorite,
            icon: Icon(
              (_isFavorite ?? false) ? Icons.favorite : Icons.favorite_border,
            ),
          ),

          IconButton(onPressed: shareArticle, icon: Icon(Icons.share)),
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

  Future<void> shareArticle() async {
    final articleText =
        '''
${widget.article.title}

${widget.article.description}

Source: ${widget.article.source.name}
''';

    await SharePlus.instance.share(
      ShareParams(
        text: articleText,
        subject: widget.article.title,
      ),
    );
  }


}
