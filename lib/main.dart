import 'package:flutter/material.dart';

import 'services/api.dart';

void main() {
  runApp(const DataApp());
}

class DataApp extends StatelessWidget {
  const DataApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'data_app',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const DataLinkProbePage(),
    );
  }
}

/// 步骤一：数据链路验证页
///
/// 先把「请求 → 判状态码 → 解析 → 建模」这条链路单独跑通，
/// 结果同时输出到控制台（debugPrint）和页面，确认无误后再做界面。
class DataLinkProbePage extends StatefulWidget {
  const DataLinkProbePage({super.key});

  @override
  State<DataLinkProbePage> createState() => _DataLinkProbePageState();
}

class _DataLinkProbePageState extends State<DataLinkProbePage> {
  String _message = '正在请求 books.json …';
  bool _ok = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _message = '正在请求 books.json …';
      _ok = false;
    });
    try {
      final books = await fetchBooks('books.json');
      debugPrint('[步骤一] fetchBooks 成功，共 ${books.length} 条');
      if (books.isNotEmpty) {
        final first = books.first;
        debugPrint('[步骤一] 第一条：${first.id}《${first.title}》'
            '${first.author} / ${first.category} / '
            '★${first.rating} / 借阅 ${first.borrowCount} 次 / ${first.month}');
      }
      setState(() {
        _ok = true;
        _message = '请求与解析成功：共 ${books.length} 条\n'
            '第一条：《${books.first.title}》（${books.first.author}）';
      });
    } catch (e) {
      debugPrint('[步骤一] 失败：$e');
      setState(() {
        _ok = false;
        _message = '请求失败：${errText(e)}\n异常类型：${e.runtimeType}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('data_app · 步骤一 数据链路')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '数据链路：http.get → 判状态码 → utf8 解码 → jsonDecode → Book 模型',
            style: TextStyle(fontSize: 13, height: 1.7),
          ),
          const SizedBox(height: 16),
          Card(
            color: _ok ? Colors.green.shade50 : Colors.orange.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_message,
                  style: const TextStyle(fontSize: 14, height: 1.8)),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _load,
            icon: const Icon(Icons.refresh),
            label: const Text('重新请求'),
          ),
          const SizedBox(height: 8),
          const Text(
            '提示：运行后在控制台（flutter run 终端）也能看到同样的结果。',
            style: TextStyle(fontSize: 12, color: Colors.black54),
          ),
        ],
      ),
    );
  }
}
