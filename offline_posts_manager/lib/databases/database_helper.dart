import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/post.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final dbPath = await getDatabasesPath();
      final path = join(dbPath, 'posts.db');

      print('Database path: $path'); // For debugging

      return await openDatabase(
        path,
        version: 1,
        onCreate: _onCreate,
        onOpen: (db) {
          print('Database opened successfully');
        },
      );
    } catch (e) {
      print('Database initialization error: $e');
      rethrow;
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    try {
      await db.execute('''
        CREATE TABLE posts(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          content TEXT NOT NULL,
          created_at TEXT NOT NULL,
          updated_at TEXT
        )
      ''');
      print('Table created successfully');
    } catch (e) {
      print('Table creation error: $e');
      rethrow;
    }
  }

  // CREATE: Add a new post
  Future<int> insertPost(Post post) async {
    try {
      final db = await database;
      return await db.insert('posts', post.toMap());
    } catch (e) {
      print('Insert error: $e');
      return -1;
    }
  }

  // READ: Get all posts
  Future<List<Post>> getAllPosts() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'posts',
        orderBy: 'created_at DESC', // Show newest first
      );

      return List.generate(maps.length, (i) {
        return Post.fromMap(maps[i]);
      });
    } catch (e) {
      print('Read error: $e');
      return [];
    }
  }

  // READ: Get a single post by ID
  Future<Post?> getPostById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'posts',
        where: 'id = ?',
        whereArgs: [id],
      );

      if (maps.isNotEmpty) {
        return Post.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      print('Get post by ID error: $e');
      return null;
    }
  }

  // UPDATE: Update an existing post
  Future<int> updatePost(Post post) async {
    try {
      final db = await database;
      return await db.update(
        'posts',
        post.toMap(),
        where: 'id = ?',
        whereArgs: [post.id],
      );
    } catch (e) {
      print('Update error: $e');
      return 0;
    }
  }

  // DELETE: Delete a post
  Future<int> deletePost(int id) async {
    try {
      final db = await database;
      return await db.delete('posts', where: 'id = ?', whereArgs: [id]);
    } catch (e) {
      print('Delete error: $e');
      return 0;
    }
  }

  // Optional: Add sample posts for initial testing
  Future<void> addSamplePosts() async {
    final existingPosts = await getAllPosts();
    if (existingPosts.isEmpty) {
      final samplePosts = [
        Post(
          title: 'Getting Started with Flutter',
          content:
              'Flutter is Google\'s UI toolkit for building natively compiled applications...',
          createdAt: DateTime.now(),
        ),
        Post(
          title: 'SQLite in Flutter',
          content:
              'SQLite is a lightweight database perfect for local storage in mobile apps...',
          createdAt: DateTime.now().subtract(Duration(days: 1)),
        ),
      ];

      for (var post in samplePosts) {
        await insertPost(post);
      }
    }
  }
}
