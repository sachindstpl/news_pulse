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
      home: const HomeScreen(),
    );
  }

}

class HomeScreen extends StatelessWidget{
 const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
     return Scaffold(
       appBar: AppBar(
         title: const Text('NewsPulse'),
       ),
       body: const Center(
         child: Text('Welcome to NewsPulse'),
       ),
     );
  }
}

