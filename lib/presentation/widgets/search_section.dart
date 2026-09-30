import 'package:flutter/material.dart';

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