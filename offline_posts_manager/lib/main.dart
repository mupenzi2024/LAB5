import 'package:flutter/material.dart';
import 'package:offline_posts_manager/databases/database_helper.dart';
import 'screens/post_list_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize database and add sample data
  final dbHelper = DatabaseHelper();
  await dbHelper.addSamplePosts();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Offline Posts Manager',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const PostListScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
