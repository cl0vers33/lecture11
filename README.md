# data_app · 课堂作业十一（第 13 周·网络访问与异步交互）

基于课程统一数据集的「图书列表 → 详情」数据应用。

## 运行

```bash
flutter pub get
flutter run -d windows   # 或 -d chrome / Android 真机
```

## 三步三提交

| 步骤 | 内容 | 提交信息 |
|---|---|---|
| 步骤一 | 数据链路：fetchBooks（超时 + 错误三分类）+ Book 模型全字段 | `feat: fetch & model books` |
| 步骤二 | FutureBuilder 三态列表 + 下拉刷新 + 详情页 | `feat: three-state list & detail` |
| 步骤三 | 上拉分页 + 本地缓存 + 关于页 | `feat: pagination, local cache & data-source note` |

## 数据来源

课程统一数据集：<https://myblog.thiswind.work/flutter-book-demos/dataset/>
（`books.json` 全量 36 条；`books_page1.json` / `books_page2.json` 各 18 条；`empty.json` 空数据）

数据为教学演示虚构数据，非真实统计。
