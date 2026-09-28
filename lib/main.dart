import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const NewsPulseApp());
}

// ============================================================
// APP
// ============================================================

class NewsPulseApp extends StatelessWidget {
  const NewsPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
        title: 'NewsPulse',
        home: const HomeScreen()
    );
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

  String selectedCategory = 'Technology';

  String searchText = '';


  final categories = [
    'Technology',
    'Sports',
    'Business',
    'Science'
  ];

   List<NewsArticle> newsArticles = [];

  bool isLoading = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();
  loadNews();
  }

  Future<void> loadNews() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final articles = await NewsApiService.fetchNews();

      setState(() {
        newsArticles = articles;
        isLoading = false;
      });
    } catch (error) {
      setState(() {
        isLoading = false;
        errorMessage = error.toString();
      });
    }

  }
  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<NewsArticle> get filteredNews {
   var result = newsArticles;

   if(selectedCategory.isNotEmpty){
     result = result
         .where(
         (article) => article.category == selectedCategory
     )
         .toList();
   }

   if(searchText.trim().isNotEmpty){
     result = result
         .where(
         (article) => article.title
             .toLowerCase()
             .contains(searchText.toLowerCase()) ||
         article.description.toLowerCase().contains(searchText.toLowerCase())
     )
         .toList();
   }

   return result;
  }

  void searchNews() {
    setState(() {
      searchText = searchController.text.trim();
    });
  }

  void clearSearch() {
    searchController.clear();
    setState(() {
      searchText = "";
    });
  }

  Future<void> openArticle(NewsArticle article) async {
    final result = await Navigator.push<bool> (
      context,
      MaterialPageRoute(
          builder: (context) {
            return ArticleDetailScreen(article: article);
          },
      )
    );

    if(!mounted) return;

    if(result == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(
          'Article marked as favourite'
        ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('NewsPulse'),
        actions: [
          IconButton(onPressed: loadNews, icon: const Icon(Icons.refresh))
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
                onSearch: searchNews,
                onClear: clearSearch
            ),

            CategorySelection(
                categories: categories,
                selectedCategory: selectedCategory,
                onCategorySelected: (category) {
                  setState(() {
                    selectedCategory = category;
                  });
                }
            ),

            const SizedBox(
              height: 20,
            ),

            Text('Latest $selectedCategory News',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold
              ),),

            const SizedBox(height: 12,),

            Expanded(child: _buildNewsContent())
          ],
        ),
      ),
    );
  }


  Widget _buildNewsContent() {
    if(isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if(errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 48,
            ),

            const SizedBox(height: 12,),

            Text(
              errorMessage!,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 16,),

            ElevatedButton(onPressed: loadNews, child: const Text('Retry'))
          ],
        ),
      );
    }

    if(filteredNews.isEmpty) {
      return const Center(
        child: Text('No News Found', style: TextStyle(fontSize: 16),),
      );
    }

    return NewsList(newsArticles: filteredNews, onArticleTap: openArticle);
  }
}




//=======================================================================
// NEWS MODEL
//=======================================================================

class NewsArticle  {
  final int id;
  final String title;
  final String category;
  final String description;

  const NewsArticle({
    required this.id,
    required this.title,
    required this.category,
    required this.description
});

  factory NewsArticle.fromJson(
      Map<String, dynamic> json,
      ) {
    return NewsArticle(
      id: json['id'] as int,
      title: json['title'] as String,
      category: _categoryFromId(
        json['id'] as int,
      ),
      description: json['body'] as String,
    );
  }

  static String _categoryFromId(int id) {
    switch (id % 4) {
      case 0: return 'Technology';

      case 1: return 'Sports';

      case 2: return 'Business';

      default : return 'Science';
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
    required this.onClear
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: TextField(
          controller: searchController,
          decoration: const InputDecoration(
              labelText: 'Search News',
              hintText: 'Enter a Keyword',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search)
          ),
          onSubmitted: (_){
            onSearch;
          },
        )),

        const SizedBox(width: 8,),

        IconButton(onPressed: onSearch, icon: Icon(Icons.search)),

        IconButton(onPressed: onClear, icon: Icon(Icons.clear))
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
    required this.onArticleTap
  });



  @override
  Widget build(BuildContext context) {
   if(newsArticles.isEmpty){
     return const Center(
      child: Text(
        'No News Found',
        style: TextStyle(
          fontSize: 16
        ),
      ),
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
       }
   );
  }

}

// ============================================================
// NEWS CARD
// ============================================================

class NewsCard extends StatelessWidget {
  final NewsArticle newsArticle;
  final VoidCallback onTap;

  const NewsCard({
    super.key,
    required this.newsArticle,
    required this.onTap
  });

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
            children:[
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    color: Colors.grey.shade300
                ),
                child: const Icon(Icons.article, size: 36,),
              ),

              const SizedBox(width: 16,),

              Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        newsArticle.title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold
                        ),
                      ),

                      const SizedBox(height: 8,),

                      Text(
                        newsArticle.category,
                        style: TextStyle(
                          color: Colors.grey.shade700,
                        ),
                      ),

                      const SizedBox(height: 8),

                      Text(
                        newsArticle.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  )
              )
            ],
          )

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
    required this.onCategorySelected
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Categories',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold
          ),
        ),

        const SizedBox(height: 12,),


        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: categories.map((category){
              final isSelected = category == selectedCategory;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(label: Text(category), selected: isSelected,
                  onSelected: (_){
                    onCategorySelected(category);
                  },),
              );
            }).toList(),
          ),
        )

      ],
    );
  }
}

class NewsStatus extends StatelessWidget {
  final String category;

  const NewsStatus({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    return Text(
      'Showing $category News',
      style: TextStyle(
          fontSize: 16
      ),
    );
  }
}



// ============================================================
// ARTICLE DETAILS SCREEN
// ============================================================
class ArticleDetailScreen extends StatefulWidget {
  final NewsArticle article;

  const ArticleDetailScreen({
    super.key,
    required this.article
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();

}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool isFavourite = false;

  void toggleFavourite(){
    setState(() {
      isFavourite = !isFavourite;
    });
  }

  void shareClicked() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(
          'This news is shared'
      ),
      ),
    );
  }

  void closeScreen(){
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
            icon: Icon(
                isFavourite ? Icons.favorite : Icons.favorite_border
            ),
          ),

          IconButton(
              onPressed: shareClicked,
              icon: Icon(Icons.share))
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
              child: const Icon(Icons.article, size: 80,),

            ),
            const SizedBox(height: 24,),
            Text(
              article.category,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              article.title,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold
              ),
            ),

            const SizedBox(height: 16),

            Text(
              article.description,
              style: const TextStyle(
                fontSize: 18,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                  onPressed: closeScreen,
                  child: const Text('Back to News')),
            )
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
  static const String apiUrl =
      'https://jsonplaceholder.typicode.com/posts';

  static Future<List<NewsArticle>> fetchNews() async {
    final response = await http.get(
      Uri.parse(apiUrl),
    );

    if(response.statusCode != 200) {
      throw Exception(
        'Failed to load news. '
            'Status code: ${response.statusCode}',
      );
    }

    final List<dynamic> jsonList = jsonDecode(response.body);

    return jsonList
        .take(20)
        .map(
        (json) => NewsArticle.fromJson(json)
    ).toList();

}
}
