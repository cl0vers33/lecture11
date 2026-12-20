/// 统一数据集模型（讲义十一 3.1：字段冻结，教师只改数值不改字段名）
///
/// 字段：id / title / category / author / rating / borrowCount / month
/// 重点：全字段建模 + 缺字段兜底（服务端裁剪字段时不能让页面崩）
class Book {
  final String id;
  final String title;
  final String category;
  final String author;
  final int rating;
  final int borrowCount;
  final String month;

  const Book({
    required this.id,
    required this.title,
    required this.category,
    required this.author,
    required this.rating,
    required this.borrowCount,
    required this.month,
  });

  /// 严格版：字段齐全时使用，类型不对会当场暴露问题
  factory Book.fromJson(Map<String, dynamic> json) => Book(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String,
        author: json['author'] as String,
        rating: (json['rating'] as num).toInt(),
        borrowCount: (json['borrowCount'] as num).toInt(),
        month: json['month'] as String,
      );

  /// 兜底版：缺字段 / null / 类型裁剪时给默认值（讲义 3.1 要求）
  factory Book.fromJsonSafe(Map<String, dynamic> json) => Book(
        id: json['id'] as String? ?? '未知',
        title: json['title'] as String? ?? '（无书名）',
        category: json['category'] as String? ?? '未分类',
        author: json['author'] as String? ?? '佚名',
        rating: (json['rating'] as num?)?.toInt() ?? 0,
        borrowCount: (json['borrowCount'] as num?)?.toInt() ?? 0,
        month: json['month'] as String? ?? '—',
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'author': author,
        'rating': rating,
        'borrowCount': borrowCount,
        'month': month,
      };
}
