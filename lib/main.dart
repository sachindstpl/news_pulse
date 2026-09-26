import 'package:flutter/material.dart';

void main() {
  runApp(const NewsPulseApp());
}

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

  final List<NewsArticle> newsArticles = [
    NewsArticle(
      title: 'Flutter continues to grow',
      category: 'Technology',
      description:
      'Flutter provides a powerful framework for building applications across multiple platforms.',
    ),
    NewsArticle(
      title: 'New technology trends in 2026',
      category: 'Technology',
      description:
      'New technologies are changing how developers build modern applications.',
    ),
    NewsArticle(
      title: 'AI is changing software development',
      category: 'Technology',
      description:
      'Artificial intelligence is becoming an important part of modern software development.',
    ),
    NewsArticle(
      title: 'Mobile development is evolving',
      category: 'Business',
      description:
      'Mobile application development continues to evolve with new tools and platforms.',
    ),
    NewsArticle(
      title: 'The future of cross-platform apps',
      category: 'Science',
      description:
      'Cross-platform development allows teams to build applications for multiple platforms.',
    ),
  ];


  final List<String> newsTitles = [
    'Flutter continues to grow',
    'New technology trends in 2026',
    'AI is changing software development',
    'Mobile development is evolving',
    'The future of cross-platform apps',
  ];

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
      appBar: AppBar(title: const Text('NewsPulse')),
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

            Expanded(child: NewsList(
              newsArticles: filteredNews,
              onArticleTap: openArticle,
            ))
          ],
        ),
      ),
    );
  }
}


//=======================================================================
// NEWS MODEL
//=======================================================================

class NewsArticle  {
  final String title;
  final String category;
  final String description;

  const NewsArticle({
    required this.title,
    required this.category,
    required this.description
});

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
