import 'package:flutter/material.dart';

import '../models/book.dart';
import '../services/api.dart';
import '../services/book_cache.dart';
import '../widgets/state_views.dart';
import 'about_page.dart';
import 'book_detail_page.dart';

/// 演示用数据源：正常 / 空 / 故障（方便现场演示三态与断网重试）
enum DemoSource { normal, empty, broken }

/// 步骤三：上拉分页（18 + 18）+ 本地缓存（先旧后新）+ 关于页入口
class HomePage extends StatefulWidget {
  final BookCache cache;

  const HomePage({super.key, required this.cache});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final ScrollController _scroll = ScrollController();

  /// 第 1 页（初始 / 刷新）——必须缓存为成员变量，避免请求风暴
  Future<List<Book>>? _future;

  /// 冷启动缓存：main 里已预加载 SharedPreferences，这里可同步读取
  List<Book>? _cached;

  /// 第 2 页追加的数据
  List<Book> _more = [];

  bool _loadingMore = false;
  bool _hasMore = false;
  DemoSource _source = DemoSource.normal;

  static const int _pageSize = 18;
  static const int _total = 36;

  @override
  void initState() {
    super.initState();
    _cached = widget.cache.read();
    _scroll.addListener(_onScroll);
    _future = _loadFirstPage();
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  String get _firstPageFile => switch (_source) {
        DemoSource.normal => kPage1File,
        DemoSource.empty => 'empty.json',
        DemoSource.broken => 'no_such_file.json',
      };

  Future<List<Book>> _loadFirstPage() async {
    final books = await fetchBooks(_firstPageFile);
    if (_source == DemoSource.normal) {
      await widget.cache.write(books); // 纪律：只有成功才写缓存
    }
    if (mounted) {
      setState(() {
        _more = [];
        _hasMore = _source == DemoSource.normal && books.length >= _pageSize;
      });
    }
    return books;
  }

  Future<void> _reload() async {
    final future = _loadFirstPage();
    setState(() => _future = future);
    try {
      await future;
    } catch (_) {
      // 错误由 FutureBuilder 的错误态展示
    }
  }

  void _changeSource(DemoSource source) {
    if (_source == source) return;
    setState(() {
      _source = source;
      _more = [];
      _hasMore = false;
      _future = _loadFirstPage();
    });
  }

  void _onScroll() {
    if (!_hasMore || _loadingMore) return;
    final position = _scroll.position;
    if (position.pixels >= position.maxScrollExtent - 120) {
      _loadMore();
    }
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    try {
      final books = await fetchBooks(kPage2File);
      if (!mounted) return;
      setState(() {
        _more = [..._more, ...books];
        _hasMore = false;
        _loadingMore = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loadingMore = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('加载更多失败：${errText(e)}')),
      );
    }
  }

  void _openDetail(Book book) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => BookDetailPage(book: book)),
    );
  }

  void _openAbout() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => AboutPage(cache: widget.cache)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('图书列表'),
        actions: [
          PopupMenuButton<DemoSource>(
            tooltip: '演示数据源',
            icon: const Icon(Icons.tune),
            onSelected: _changeSource,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: DemoSource.normal,
                child: Text('正常数据（36 条）'),
              ),
              PopupMenuItem(
                value: DemoSource.empty,
                child: Text('空数据（empty.json）'),
              ),
              PopupMenuItem(
                value: DemoSource.broken,
                child: Text('故障地址（404）'),
              ),
            ],
          ),
          IconButton(
            tooltip: '刷新',
            onPressed: _reload,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: '关于',
            onPressed: _openAbout,
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: FutureBuilder<List<Book>>(
        future: _future,
        // 先旧后新：future 还在等网络时，先把缓存喂给首帧
        initialData: _source == DemoSource.normal ? _cached : null,
        builder: (context, snap) {
          final waiting = snap.connectionState != ConnectionState.done;
          final fallback = _source == DemoSource.normal ? _cached : null;

          if (snap.hasError) {
            // 断网时缓存顶着：不白屏，同时给出错误原因
            if (fallback != null && fallback.isNotEmpty) {
              return _buildList(
                fallback,
                banner: '网络异常：${errText(snap.error!)} · 正在显示本地缓存',
              );
            }
            return ErrorView(msg: errText(snap.error!), onRetry: _reload);
          }

          final base = snap.data;
          if (base == null) return const LoadingView();
          if (base.isEmpty && _more.isEmpty && !waiting) {
            return EmptyView(onRefresh: _reload);
          }
          return _buildList(base, showProgress: waiting);
        },
      ),
    );
  }

  Widget _buildList(
    List<Book> base, {
    String? banner,
    bool showProgress = false,
  }) {
    final items = <Book>[...base, ..._more];
    return RefreshIndicator(
      onRefresh: _reload,
      child: ListView.builder(
        controller: _scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        itemCount: items.length + 2,
        itemBuilder: (context, index) {
          if (index == 0) {
            return _ListHeader(
              loaded: items.length,
              showProgress: showProgress,
              banner: banner,
              source: _source,
            );
          }
          if (index <= items.length) {
            final book = items[index - 1];
            return _BookCard(book: book, onTap: () => _openDetail(book));
          }
          return _Footer(
            hasMore: _hasMore,
            loading: _loadingMore,
            count: items.length,
          );
        },
      ),
    );
  }
}

class _ListHeader extends StatelessWidget {
  final int loaded;
  final bool showProgress;
  final String? banner;
  final DemoSource source;

  const _ListHeader({
    required this.loaded,
    required this.showProgress,
    required this.banner,
    required this.source,
  });

  String get _text => switch (source) {
        DemoSource.normal =>
          '已加载 $loaded/36 条 · 下拉刷新 · 继续下滑加载第 2 页',
        DemoSource.empty => '数据源：empty.json（HTTP 200 + 空数组，用于演示空态）',
        DemoSource.broken => '数据源：不存在的文件（用于演示错误态与重试）',
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.indigo.shade50,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_text, style: const TextStyle(fontSize: 12, height: 1.6)),
          if (banner != null) ...[
            const SizedBox(height: 4),
            Text(
              banner!,
              style: TextStyle(fontSize: 12, color: Colors.red.shade700),
            ),
          ],
          if (showProgress) ...[
            const SizedBox(height: 6),
            const LinearProgressIndicator(minHeight: 2),
          ],
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final bool hasMore;
  final bool loading;
  final int count;

  const _Footer({
    required this.hasMore,
    required this.loading,
    required this.count,
  });

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Text(
          hasMore ? '继续下滑加载更多…' : '— 已全部加载（$count 条）—',
          style: const TextStyle(fontSize: 12, color: Colors.black45),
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
