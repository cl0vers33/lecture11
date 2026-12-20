import 'package:flutter_test/flutter_test.dart';

import 'package:data_app/models/book.dart';

void main() {
  test('fromJson 解析完整字段', () {
    final book = Book.fromJson({
      'id': 'b01',
      'title': '跨平台之路',
      'category': '计算机技术',
      'author': '张承志',
      'rating': 5,
      'borrowCount': 9,
      'month': '1月',
    });
    expect(book.id, 'b01');
    expect(book.title, '跨平台之路');
    expect(book.rating, 5);
    expect(book.borrowCount, 9);
  });

  test('fromJsonSafe 缺字段时给出兜底值', () {
    final book = Book.fromJsonSafe({
      'id': 'b02',
      'title': '山河故人',
      // 故意缺 category/author/rating/borrowCount/month
    });
    expect(book.category, '未分类');
    expect(book.author, '佚名');
    expect(book.rating, 0);
    expect(book.borrowCount, 0);
    expect(book.month, '—');
  });
}
