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

            NewsStatus(category: selectedCategory)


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
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const CategorySelection({
    super.key,
    required this.selectedCategory,
    required this.onCategorySelected
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Technology',
      'Sports',
      'Business'
    ];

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

        Row(
          children: categories.map((category) {
            final isSelected = category == selectedCategory;

            return Padding(
              padding: EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(category), selected: isSelected, onSelected: (_) {
                onCategorySelected(category);
              },),
            );
          }).toList(),

        ),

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
