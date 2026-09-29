import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'dart:developer' as dev;
void main() {
  runApp(
    ChangeNotifierProvider(create: (_) => NewsProvider(),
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
// ============================================================
// HOME SCREEN
// ============================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();


  final categories = ['Technology', 'Sports', 'Business', 'Science'];

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback(
        (_) {
          context.read<NewsProvider>().loadNews();
        },
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ==========================================================
  // NAVIGATION
  // ==========================================================

  Future<void> openArticle(NewsArticle article) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return ArticleDetailScreen(article: article);
        },
      ),
    );

    if (!mounted) return;

    if (result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Article marked as favourite')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('NewsPulse'),
        actions: [
          IconButton(onPressed: () {
            context.read<NewsProvider>().loadNews();
          }, icon: const Icon(Icons.refresh)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const WelcomeHeader(),

            const SizedBox(height: 20),

            SearchSection(
              searchController: searchController,
              onSearch: (){
                context.read<NewsProvider>().searchNews(
                  searchController.text,
                );
              },
              onClear: () {
                searchController.clear();
                context
                .read<NewsProvider>().clearSearch();
              },
            ),

            const SizedBox(height: 20),

            Consumer<NewsProvider>(
              builder: (context, provider, child) {
                return CategorySelection(
                    categories: categories,
                    selectedCategory: provider.selectedCategory,
                    onCategorySelected: (category) {
                      provider.selectCategory(category);
                    });
              },
            ),


            const SizedBox(height: 20),

            Consumer<NewsProvider>(
              builder: (context, provider, child) {
                return Text(
                  'Latest '
                      '${provider.selectedCategory} News',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold
                  ),
                );
              },
            ),

            const SizedBox(height: 12),

            Expanded(child:
            Consumer<NewsProvider>(
              builder: (context, provider, child) {
                return _buildNewsContent(provider);
              },
            )),
          ],
        ),
      ),
    );
  }

  Widget _buildNewsContent(
      NewsProvider provider
      ) {
    if (provider.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),

            const SizedBox(height: 12),

            Text(provider.errorMessage!, textAlign: TextAlign.center),

            const SizedBox(height: 16),

            ElevatedButton(onPressed: provider.loadNews, child: const Text('Retry')),
          ],
        ),
      );
    }

    if (provider.filteredNews.isEmpty) {
      return const Center(
        child: Text('No News Found', style: TextStyle(fontSize: 16)),
      );
    }

    return NewsList(newsArticles: provider.filteredNews, onArticleTap: openArticle);
  }
}

//=======================================================================
// NEWS ARTICLE MODEL
//=======================================================================

class NewsArticle {
  final int id;
  final String title;
  final NewsCategory category;
  final String description;
  final Author author;
  final NewsSource source;
  final String? imageUrl;
  final DateTime? publishedAt;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this. author,
    required this.source,
     this.imageUrl,
     this.publishedAt
  });

  factory NewsArticle.fromJson(Map<String, dynamic> json) {

    final id = json['id'] as int;
    return NewsArticle(
      id: id,
      title: json['title'] as String,
      category: _categoryFromId(id),
      description: json['body'] as String,
      author: Author(id: json['userId'] as int,
          name: 'User ${json['userId']}',
          email: null),

      source: const NewsSource(name: 'JSONPlaceholder',
      website: 'https://jsonplaceholder.typicode.com/'),

      imageUrl: null,
      publishedAt: null
    );
  }

  // ----------------------------------------------------------
  // DART OBJECT → JSON
  // ----------------------------------------------------------
Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': description,
      'category': category.label,
      'author': author.toJson(),
      'source': source.toJson(),
      'imageUrl': imageUrl,
      'publishedAt': publishedAt?.toIso8601String(),
    };
}

  static NewsCategory _categoryFromId(int id) {
    switch (id % 4) {
      case 0:
        return NewsCategory.technology;

      case 1:
        return NewsCategory.sports;

      case 2:
        return NewsCategory.business;

      default:
        return NewsCategory.science;
    }
  }
}

class SearchSection extends StatelessWidget {
  final TextEditingController searchController;
  final VoidCallback onSearch;
  final VoidCallback onClear;

  const SearchSection({
    super.key,
    required this.searchController,
    required this.onSearch,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,
            decoration: const InputDecoration(
              labelText: 'Search News',
              hintText: 'Enter a Keyword',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
            ),
            onSubmitted: (_) {
              onSearch;
            },
          ),
        ),

        const SizedBox(width: 8),

        IconButton(onPressed: onSearch, icon: Icon(Icons.search)),

        IconButton(onPressed: onClear, icon: Icon(Icons.clear)),
      ],
    );
  }
}

//=============================================================
// NEWS LIST
//=============================================================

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

// ============================================================
// NEWS CARD
// ============================================================

class NewsCard extends StatelessWidget {
  final NewsArticle newsArticle;
  final VoidCallback onTap;

  const NewsCard({super.key, required this.newsArticle, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade300,
                ),
                child: const Icon(Icons.article, size: 36),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      newsArticle.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      newsArticle.category.label,
                      style: TextStyle(color: Colors.grey.shade700),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      newsArticle.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class WelcomeHeader extends StatelessWidget {
  const WelcomeHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Welcome to NewsPulse',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),

        SizedBox(height: 8),

        Text('Stay updated with the latest news.'),
      ],
    );
  }
}

class CategorySelection extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategorySelection({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(  'Categories',
    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    ),

        const SizedBox(height: 12),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((category) {
              final isSelected = category == selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(category),
                  selected: isSelected,
                  onSelected: (_) {
                    onCategorySelected(category);
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}

class NewsStatus extends StatelessWidget {
  final String category;

  const NewsStatus({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Text('Showing $category News', style: TextStyle(fontSize: 16));
  }
}

// ============================================================
// ARTICLE DETAILS SCREEN
// ============================================================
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

// ============================================================
// API SERVICE
// ============================================================
class NewsApiService {
  static const String apiUrl = 'https://jsonplaceholder.typicode.com/posts';

  static Future<List<NewsArticle>> fetchNews() async {
    final response = await http.get(Uri.parse(apiUrl));

    if (response.statusCode != 200) {
      throw Exception(
        'Failed to load news. '
        'Status code: ${response.statusCode}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    dev.log('Tprint ${jsonList.toString()}');
    return jsonList.take(20).map(
        (json) => NewsArticle.fromJson(
          json as Map<String, dynamic>,
        ),
        ).toList();
  }
}


// ============================================================
// ENUM
// ============================================================
enum NewsCategory {
  technology('Technology'),
  sports('Sports'),
  business('Business'),
  science('Science');

  final String label;
  const NewsCategory(this.label);
}

// ============================================================
// AUTHOR MODEL
// ============================================================
class Author {
  final int id;
  final String name;
  final String? email;

  const Author({
    required this.id,
    required this.name,
     this.email
});

  factory Author.fromJson(
      Map<String, dynamic> json
      ) {
    return Author(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String?
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
    };
  }
}
// ============================================================
// NEWS SOURCE MODEL
// ============================================================
class NewsSource {
  final String name;
  final String? website;

  const NewsSource({
    required this.name,
    this.website
  });

  factory NewsSource.fromJson(
      Map<String, dynamic> json
      ) {
    return NewsSource(name: json['name'] as String,
    website: json['website'] as String?);
  }

  Map<String,dynamic> toJson() {
    return {
      'name': name,
      'website': website,
    };
  }
}


// ============================================================
// NEWS PROVIDER
// ============================================================
class NewsProvider extends ChangeNotifier {
  // ----------------------------------------------------------
  // STATE
  // ----------------------------------------------------------

  List<NewsArticle> _newsArticles = [];
  bool _isLoading = false;
  String? _errorMessage;
  String _selectedCategory = 'Technology';
  String _searchText = "";

  // ----------------------------------------------------------
  // GETTERS
  // ----------------------------------------------------------

  List<NewsArticle> get newsArticles => _newsArticles;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedCategory => _selectedCategory;
  String get searchText => _searchText;

  // ----------------------------------------------------------
  // FILTERED NEWS
  // ----------------------------------------------------------

  List<NewsArticle> get filteredNews {
    var result = _newsArticles;
    dev.log('Tprint22 ${result.toString()}');

    if (_selectedCategory.isNotEmpty) {
      result = result
          .where((article) => article.category.label == _selectedCategory)
          .toList();
      dev.log('Tprint33 ${result.toString()}');

      if (_searchText.trim().isNotEmpty) {
        result = result
            .where(
              (article) =>
                  article.title.toLowerCase().contains(_searchText.trim().toLowerCase()),
            )
            .toList();
      }
    }
    dev.log('Tprint44r ${result.toString()}');

    return result;
  }
// ----------------------------------------------------------
// LOAD NEWS
// ----------------------------------------------------------

Future<void> loadNews() async {
    _isLoading = true;
    _errorMessage = null;

    notifyListeners();

    try {
      final articles = await NewsApiService.fetchNews();
      dev.log('Tprint11 ${articles.toString()}');

      _newsArticles = articles;
      _isLoading = false;
      notifyListeners();
    } catch(error) {
      _isLoading = false;
      _errorMessage = error.toString();

      notifyListeners();
    }
}

// ----------------------------------------------------------
// CATEGORY
// ----------------------------------------------------------
void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
}

// ----------------------------------------------------------
// SEARCH
// ----------------------------------------------------------
void searchNews(String searchText) {
    _searchText = searchText.trim();
    notifyListeners();

}

void clearSearch() {
    _searchText = '';
    notifyListeners();
}

}
