import 'package:flutter/material.dart';
import 'package:news_pulse/presentation/providers/favorites_provider.dart';
import 'package:provider/provider.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();

}

class _FavoriteScreenState extends State<FavoriteScreen> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback(
            (_) {
          if (!mounted) return;
          context.read<FavoritesProvider>().loadFavorites();
        }
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorite Article'),
      ),

      body: Consumer<FavoritesProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (provider.errorMessage != null && provider.favorites.isEmpty) {
              return Center(
                child: Text(
                  'Could not load favorites.\n'
                      '${provider.errorMessage}',
                  textAlign: TextAlign.center,
                ),
              );
            }

            if (provider.favorites.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 56,
                    ),
                    SizedBox(height: 12),
                    Text('No favorite articles yet.'),
                  ],
                ),
              );
            }

            return ListView.builder(
                itemCount: provider.favorites.length,
                itemBuilder: (context, index) {
                  final article =
                  provider.favorites[index];

                  return ListTile(
                    leading: const Icon(Icons.favorite),
                    title: Text(article.title),
                    subtitle: Text(article.description),
                    trailing: IconButton(onPressed: () async {
                      try {
                        await context
                            .read<FavoritesProvider>()
                            .toggleFavorite(article);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Favorite removed',
                            ),
                          ),
                        );
                      } catch (_) {
                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context)
                            .showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Could not update favorite',
                            ),
                          ),
                        );
                      }
                    },
                        icon: const Icon(Icons.delete)),
                  );
                }
            );
          }
      ),

    );
  }

}
