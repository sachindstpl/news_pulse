import 'package:flutter/cupertino.dart';
import 'package:news_pulse/domain/entities/news_user.dart';

class UserList extends StatelessWidget {
  final List<NewsUser> newsUsers;

  const UserList({super.key, required this.newsUsers});

  @override
  Widget build(BuildContext context) {
    if (newsUsers.isEmpty) {
      return const Center(
        child: Text('No Users Found', style: TextStyle(fontSize: 16)),
      );
    }

    return ListView.builder(
      itemCount: newsUsers.length,
      padding: EdgeInsets.all(5),
      itemBuilder: (context, index) {
        final user = newsUsers[index];
        return Text('${user.name} ${user.address.city}',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18));
      },
    );
  }
}
