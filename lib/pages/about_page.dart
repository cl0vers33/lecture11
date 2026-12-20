import 'package:flutter/material.dart';

import '../services/book_cache.dart';

/// 关于页：数据来源、教学声明、缓存管理、AI 使用说明
class AboutPage extends StatefulWidget {
  final BookCache cache;

  const AboutPage({super.key, required this.cache});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  DateTime? _cacheTime;

  @override
  void initState() {
    super.initState();
    _cacheTime = widget.cache.readTime();
  }

  Future<void> _clearCache() async {
    await widget.cache.clear();
    if (!mounted) return;
    setState(() => _cacheTime = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('本地缓存已清空，下次启动将走网络')),
    );
  }

  String _format(DateTime time) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${time.year}-${two(time.month)}-${two(time.day)} '
        '${two(time.hour)}:${two(time.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('关于')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('数据来源',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            '课程统一数据集（课堂发布地址，唯一基准）：\n'
            'https://myblog.thiswind.work/flutter-book-demos/dataset/\n\n'
            '使用文件：\n'
            '· books_page1.json（第 1 页，18 条）\n'
            '· books_page2.json（第 2 页，18 条）\n'
            '· books.json（全量 36 条，用于调试）\n'
            '· empty.json（空数据，用于空态演示）',
            style: TextStyle(fontSize: 13, height: 1.8),
          ),
          const Divider(height: 32),
          const Text('教学声明',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            '本应用为课程教学演示项目，数据集为虚构数据，非真实统计，'
            '不代表任何真实图书借阅情况。',
            style: TextStyle(fontSize: 13, height: 1.8),
          ),
          const Divider(height: 32),
          const Text('本地缓存',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            _cacheTime == null
                ? '当前没有缓存（下次成功请求后自动写入）'
                : '最近一次缓存时间：${_format(_cacheTime!)}',
            style: const TextStyle(fontSize: 13, height: 1.8),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _clearCache,
            icon: const Icon(Icons.delete_outline, size: 18),
            label: const Text('清空本地缓存'),
          ),
          const Divider(height: 32),
          const Text('AI 使用说明',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            '本项目使用 TraeCode（AI 编程助手）辅助生成代码骨架、'
            '整理注释与文档；所有功能均在本地实际运行验证，'
            '请求、分页、缓存、三态均逐项手动测试。\n'
            '详细说明见仓库 README 的「AI 使用说明」一节。',
            style: TextStyle(fontSize: 13, height: 1.8),
          ),
        ],
      ),
    );
  }
}
