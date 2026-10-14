import 'package:flutter/material.dart';
import 'package:news_pulse/domain/entities/news_article.dart';
import 'package:news_pulse/presentation/providers/news_provider.dart';
import 'package:news_pulse/presentation/screens/article_detail_screen.dart';
import 'package:news_pulse/presentation/screens/favorite_screen.dart';
import 'package:news_pulse/presentation/screens/setting_screen.dart';
import 'package:news_pulse/presentation/widgets/category_section.dart';
import 'package:news_pulse/presentation/widgets/connectivity_banner.dart';
import 'package:news_pulse/presentation/widgets/news_list.dart';
import 'package:news_pulse/presentation/widgets/search_section.dart';
import 'package:news_pulse/presentation/widgets/user_list.dart';
import 'package:news_pulse/presentation/widgets/welcome_header.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  final categories = ['Technology', 'Sports', 'Business', 'Science'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().loadNews();
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsProvider>().loadUsers();
    });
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

    if (result == true && mounted) {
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
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                    const SettingScreen(),
                ),
              );
            },
            icon: const Icon(Icons.settings),
          ),
          IconButton(onPressed: () {
            Navigator.push(context,
                MaterialPageRoute(
                  builder: (_) => const FavoriteScreen(),
                ));
          }, icon: const Icon(Icons.favorite)),
          IconButton(
            onPressed: () {
              context.read<NewsProvider>().loadNews();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ConnectivityBanner(),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const WelcomeHeader(),

                const SizedBox(height: 20),

                SearchSection(
                  searchController: searchController,
                  onSearch: () {
                    context.read<NewsProvider>().searchNews(searchController.text);
                  },
                  onClear: () {
                    searchController.clear();
                    context.read<NewsProvider>().clearSearch();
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
                      },
                    );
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
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),

                const SizedBox(height: 12),

                Expanded(
                  child: Consumer<NewsProvider>(
                    builder: (context, provider, child) {
                      return _buildNewsContent(provider);
                    },
                  ),
                ),

                Expanded(
                  child: Consumer<NewsProvider>(
                    builder: (context, provider, child) {
                      return _buildUserContent(provider);
                    },
                  ),
                ),
              ],
            )

            )
          ],
        ),
      ),
    );

  }

  Widget _buildNewsContent(NewsProvider provider) {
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

            ElevatedButton(
              onPressed: provider.loadNews,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.filteredNews.isEmpty) {
      return const Center(
        child: Text('No News Found', style: TextStyle(fontSize: 16)),
      );
    }

    return RefreshIndicator(
      onRefresh: () {
        return context.read<NewsProvider>().refreshNews();
      },
      child: NewsList(
        newsArticles: provider.filteredNews,
        onArticleTap: openArticle,
      ),
    );
  }

  Widget _buildUserContent(NewsProvider provider) {
    if (provider.isLoadingUsers) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessageForGetUsers != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),

            const SizedBox(height: 12),

            Text(provider.errorMessage!, textAlign: TextAlign.center),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: provider.loadUsers,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (provider.newsUsers.isEmpty) {
      return const Center(
        child: Text('No User Found', style: TextStyle(fontSize: 16)),
      );
    }

    return RefreshIndicator(
      onRefresh: () {
        return context.read<NewsProvider>().loadUsers();
      },
      child: UserList(newsUsers: provider.newsUsers),
    );
  }
}
