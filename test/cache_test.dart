import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:data_app/models/book.dart';
import 'package:data_app/services/book_cache.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('缓存写入、读取、清空', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final cache = BookCache(prefs);

    expect(cache.read(), isNull);

    await cache.write(const [
      Book(
        id: 'b01',
        title: '跨平台之路',
        category: '计算机技术',
        author: '张承志',
        rating: 5,
        borrowCount: 9,
        month: '1月',
      ),
    ]);

    final loaded = cache.read();
    expect(loaded, isNotNull);
    expect(loaded!.length, 1);
    expect(loaded.first.title, '跨平台之路');
    expect(cache.readTime(), isNotNull);

    await cache.clear();
    expect(cache.read(), isNull);
    expect(cache.readTime(), isNull);
  });
}
