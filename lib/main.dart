import 'package:flutter/material.dart';

void main() {
  runApp(const NewsPulseApp());
}

class NewsPulseApp extends StatelessWidget {
  const NewsPulseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'NewsPulse', home: const HomeScreen());
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<StatefulWidget> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'Technology';

  final categories = [
    'Technology',
    'Sports',
    'Business',
    'Science'
  ];

  final List<String> newsTitles = [
    'Flutter continues to grow',
    'New technology trends in 2026',
    'AI is changing software development',
    'Mobile development is evolving',
  ];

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

            const SizedBox(height: 24),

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
              height: 24,
            ),

            Text('Latest $selectedCategory News',
              style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold
              ),),

            const SizedBox(height: 12,),

            Expanded(child: NewsList(newsTitles: newsTitles))
           // NewsList(newsTitles: newsTitles)
          ],
        ),
      ),
    );
  }
}

class NewsList extends StatelessWidget {
  final List<String> newsTitles;

  const NewsList({
    super.key,
    required this.newsTitles
  });



  @override
  Widget build(BuildContext context) {
    return ListView.builder(
        itemCount: newsTitles.length,
        itemBuilder: (context, index)
        {
          return NewsCard(title: newsTitles[index]);
        });
  }

}

class NewsCard extends StatelessWidget {
  final String title;

  const NewsCard({
    super.key,
    required this.title
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                      title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold
                      ),
                    ),

                    const SizedBox(height: 8,),

                    const Text(
                      'Read the latest news and updates from around the world.',
                    )
                  ],
                )
            )
          ],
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
