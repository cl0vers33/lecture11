import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/book.dart';

/// 课程统一数据集（讲义十一 2.2：课堂发布地址为唯一基准）
const String kDatasetBase =
    'https://myblog.thiswind.work/flutter-book-demos/dataset/';

/// 分页文件（第 1 页 / 第 2 页各 18 条，合计 36 条）
const String kPage1File = 'books_page1.json';
const String kPage2File = 'books_page2.json';

/// 业务异常：把底层异常翻译成「用户看得懂的话 + 可分类上报的 kind」
/// kind 取值：socket（网络层）/ timeout（超时）/ http（业务层）/ parse（解析）
class AppException implements Exception {
  final String kind;
  final String userMsg;

  const AppException(this.kind, this.userMsg);

  @override
  String toString() => '[$kind] $userMsg';
}

/// 三分类错误 → 用户可读提示
String errText(Object error) {
  if (error is AppException) return error.userMsg;
  final s = error.toString();
  if (s.contains('Socket') ||
      s.contains('Failed to fetch') ||
      s.contains('Connection')) {
    return '网络不可用，请检查网络连接';
  }
  if (s.contains('Timeout')) return '请求超时，请稍后再试';
  return '服务异常，请稍后再试';
}

/// 请求一个数据集文件并解析成 Book 列表。
/// 五要素：Uri、8 秒超时、状态码、解码、错误三分类。
Future<List<Book>> fetchBooks(String file) async {
  final uri = Uri.parse('$kDatasetBase$file');
  try {
    final resp = await http.get(uri).timeout(const Duration(seconds: 8));
    if (resp.statusCode != 200) {
      throw AppException('http', '服务异常（HTTP ${resp.statusCode}），请稍后再试');
    }
    // 用 bodyBytes + utf8 解码，避免中文乱码
    final data = jsonDecode(utf8.decode(resp.bodyBytes));
    if (data is! List) {
      throw const AppException('parse', '数据格式异常，请稍后再试');
    }
    return [
      for (final item in data) Book.fromJsonSafe(item as Map<String, dynamic>)
    ];
  } on AppException {
    rethrow;
  } on TimeoutException {
    throw const AppException('timeout', '请求超时，请稍后再试');
  } on http.ClientException {
    throw const AppException('socket', '网络不可用，请检查网络连接');
  } catch (_) {
    throw const AppException('parse', '数据解析失败，请稍后再试');
  }
}
