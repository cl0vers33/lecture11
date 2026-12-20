import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/api.dart';
import '../widgets/state_views.dart';
import 'book_detail_page.dart';

/// 步骤二：FutureBuilder 三态列表 + 下拉刷新 + 详情页
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  /// 关键点：Future 必须是成员变量，不能在 build 里现场调用
  /// （build 里调用会因每次重建而反复发请求——请求风暴）
  Future<List<Book>>? _future;

  @override
  void initState() {
    super.initState();
    _future = fetchBooks('books.json');
  }

  Future<void> _reload() async {
    final future = fetchBooks('books.json');
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // 错误交给 FutureBuilder 的错误态展示
    }
  }

  void _openDetail(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookDetailPage(book: book)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图书列表'),
        actions: [
          IconButton(
            tooltip: '刷新',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: FutureBuilder<List<Book>>(
          future: _future,
          builder: (context, snap) {
            // 三态口诀：没好 / 坏了 / 空了
            if (snap.connectionState != ConnectionState.done) {
              return const LoadingView();
            }
            if (snap.hasError) {
              return ErrorView(
                msg: errText(snap.error!),
                onRetry: _reload,
              );
            }
            final books = snap.data!;
            if (books.isEmpty) {
              return EmptyView(onRefresh: _reload);
            }
            return ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(12),
              itemCount: books.length,
              itemBuilder: (context, i) => _BookCard(
                book: books[i],
                onTap: () => _openDetail(books[i]),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _BookCard extends StatelessWidget {
  final Book book;
  final VoidCallback onTap;

  const _BookCard({required this.book, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                child: Text(book.id, style: const TextStyle(fontSize: 10)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${book.author} · ${book.category} · ${book.month}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(fontSize: 12, color: Colors.black54),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '★' * book.rating,
                    style:
                        const TextStyle(fontSize: 11, color: Colors.orange),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '借阅 ${book.borrowCount}',
                    style:
                        const TextStyle(fontSize: 11, color: Colors.black45),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
