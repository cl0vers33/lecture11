import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/book.dart';

/// 本地缓存：保存最近一次成功拿到的第一页数据（先旧后新）
///
/// 纪律：
/// 1. 只有请求成功才写缓存（不能把错误页写进去）；
/// 2. 缓存要可清理（关于页提供入口）；
/// 3. 冷启动先读缓存渲染，再去后台刷新。
class BookCache {
  static const String _dataKey = 'data_app:books:page1';
  static const String _timeKey = 'data_app:books:time';

  final SharedPreferences prefs;

  BookCache(this.prefs);

  /// 同步读取缓存（配合 main 里预加载 SharedPreferences，首帧即可显示）
  List<Book>? read() {
    final raw = prefs.getString(_dataKey);
    if (raw == null) return null;
    try {
      final data = jsonDecode(raw) as List;
      return [
        for (final item in data)
          Book.fromJsonSafe(item as Map<String, dynamic>)
      ];
    } catch (_) {
      return null;
    }
  }

  DateTime? readTime() {
    final ms = prefs.getInt(_timeKey);
    return ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms);
  }

  Future<void> write(List<Book> books) async {
    await prefs.setString(
      _dataKey,
      jsonEncode([for (final book in books) book.toJson()]),
    );
    await prefs.setInt(_timeKey, DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> clear() async {
    await prefs.remove(_dataKey);
    await prefs.remove(_timeKey);
  }
}
