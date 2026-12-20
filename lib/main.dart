import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/home_page.dart';
import 'services/book_cache.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // 预加载 SharedPreferences：让首帧就能同步读到缓存（冷启动先显旧数据）
  final prefs = await SharedPreferences.getInstance();
  runApp(DataApp(cache: BookCache(prefs)));
}

class DataApp extends StatelessWidget {
  final BookCache cache;

  const DataApp({super.key, required this.cache});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'data_app',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: HomePage(cache: cache),
    );
  }
}
