import 'package:flutter/material.dart';

import '../models/book.dart';

/// 详情页：显示统一数据集全部字段（第 7 课路由复用）
class BookDetailPage extends StatelessWidget {
  final Book book;

  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('图书详情')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            book.title,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            '${book.author} · ${book.category}',
            style: const TextStyle(fontSize: 14, color: Colors.black54),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                _row('编号', book.id),
                _row('分类', book.category),
                _row('作者', book.author),
                _row('评分', '${'★' * book.rating}（${book.rating}/5）'),
                _row('借阅次数', '${book.borrowCount} 次'),
                _row('入榜月份', book.month),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '数据来源：课程统一数据集（教学演示虚构数据，非真实统计）',
            style: TextStyle(fontSize: 12, color: Colors.black45),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) {
    return ListTile(
      dense: true,
      title: Text(label, style: const TextStyle(fontSize: 13)),
      trailing: Text(value, style: const TextStyle(fontSize: 13)),
    );
  }
}
