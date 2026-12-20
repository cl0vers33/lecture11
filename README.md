# data_app · 课堂作业十一（第 13 周：网络访问与异步交互）

基于课程统一数据集的「图书列表 → 详情」数据应用，完整实现：

**网络请求 → JSON 模型化 → FutureBuilder 三态 → 下拉刷新 / 上拉分页 → 本地缓存（先旧后新）→ 数据来源标注**

![运行截图](docs/screenshot-web.png)

## 一、运行

```bash
flutter pub get
flutter run -d windows    # 或 -d chrome / Android 真机
```

## 二、功能清单（对照作业要求）

| 序 | 要求 | 实现位置 | 说明 |
|---|---|---|---|
| 1 | 统一数据集模型化（全字段＋缺字段兜底） | `lib/models/book.dart` | 7 个字段全建模；`fromJson` 严格版 + `fromJsonSafe` 兜底版 |
| 2 | 加载 / 错误 / 空三态（错误可重试） | `lib/pages/home_page.dart`、`lib/widgets/state_views.dart` | `connectionState` 判 loading，`hasError` 判错误并给重试，空列表单独给 `EmptyView` |
| 3 | 下拉刷新与上拉加载 | `lib/pages/home_page.dart` | `RefreshIndicator` + `ScrollController` 触底加载第 2 页（18 + 18） |
| 4 | 最近一次结果本地缓存（冷启动有效） | `lib/services/book_cache.dart` | 成功才写缓存；冷启动先渲染缓存再后台刷新；关于页可清空 |
| 5 | AI 使用标注与数据来源标注 | 本 README + 关于页 | 数据来源、教学声明、AI 使用说明均可见 |

额外：顶部菜单可切换「正常 / 空数据 / 故障地址」三种数据源，用于现场演示三态（`empty.json`、不存在的文件名）。

## 三、三步三提交

| 提交信息 | 内容 |
|---|---|
| `feat: fetch & model books` | 步骤一：工程骨架、`fetchBooks`（8 秒超时 + 错误三分类）、`Book` 全字段模型、控制台链路验证 |
| `feat: three-state list & detail` | 步骤二：`FutureBuilder` 三态列表、下拉刷新、详情页（全部字段） |
| `feat: pagination, local cache & data-source note` | 步骤三：上拉分页、先旧后新缓存、关于页与来源标注 |

## 四、目录结构

```
lib/
├── main.dart                 # 入口：预加载 SharedPreferences，注入缓存
├── models/book.dart          # Book 模型（fromJson / fromJsonSafe / toJson）
├── services/
│   ├── api.dart              # fetchBooks：超时、状态码、utf8 解码、三分类
│   └── book_cache.dart       # 本地缓存：成功才写、可清理、带时间戳
├── pages/
│   ├── home_page.dart        # 三态列表 + 刷新 + 分页 + 数据源切换
│   ├── book_detail_page.dart # 详情页（全部字段）
│   └── about_page.dart       # 数据来源 / 教学声明 / 缓存管理 / AI 说明
└── widgets/state_views.dart  # LoadingView / ErrorView / EmptyView
```

## 五、数据来源与合规

- 数据来源：课程统一数据集 <https://myblog.thiswind.work/flutter-book-demos/dataset/>
  - `books.json` 全量 36 条；`books_page1.json` / `books_page2.json` 各 18 条；`empty.json` 空数据
- 声明：**数据集为教学演示虚构数据，非真实统计**，不代表任何真实图书借阅情况。
- 网络访问仅使用课程统一数据集地址，未访问其他公网 API。

## 六、三态与断网演示步骤

1. **正常态**：进入即加载第 1 页，下滑触底加载第 2 页，共 36 条。
2. **空态**：右上角菜单选「空数据（empty.json）」→ 展示空态视图（不是错误）。
3. **错误态**：菜单选「故障地址（404）」→ 展示错误提示 + 重试按钮。
4. **断网重试**：正常数据加载成功后断开网络（或开飞行模式）再下拉刷新 → 顶部提示网络异常，列表仍显示缓存；恢复网络点重试 → 正常。
5. **冷启动缓存**：成功加载后关闭应用重新打开 → 首帧直接显示缓存列表，随后后台刷新。

## 七、缓存策略

- 实现：`shared_preferences` 保存 JSON 字符串 + 时间戳（跨 Windows / Android / Web，行为一致）。
- 纪律一：**只有 HTTP 200 且解析成功才写缓存**，错误页绝不入库。
- 纪律二：缓存可清理（关于页「清空本地缓存」）。
- 策略：**先旧后新**——首帧渲染缓存保证秒开，网络成功后替换为最新数据；刷新失败时缓存顶着，不白屏。

## 八、AI 使用说明

- 使用工具：TraeCode（AI 编程助手）。
- 使用范围：生成工程骨架、`Book` 模型与请求层初稿、页面布局与注释整理、本文档初稿。
- 验证方式：`flutter test` 通过（模型解析、缓存读写）；`flutter build web --release` 编译通过；构建产物在 Chrome 中启动并截图（见上方截图，首屏 18 条）。
- 三态、分页、冷启动缓存的行为由代码路径实现，课堂现场按第六节步骤演示验收。
- 未使用 AI 生成的内容：运行截图、现场演示结论。
- 选做任务（防抖/取消、缓存对比实验、错误分类上报落日志）本仓库未包含。

## 九、验证记录

| 项 | 结果 |
|---|---|
| `flutter test` | 全部通过（book_test / cache_test，共 3 个用例） |
| `flutter build web --release` | 编译通过 |
| 首屏渲染 | 已截图 `docs/screenshot-web.png`：18/36 条，字段完整 |
| 三态 / 分页 / 缓存 | 已实现，按第六节步骤现场演示 |
| 数据来源标注 | 关于页 + 详情页底部 + README 三处 |

> 说明：本机未开启 Windows 开发者模式（插件需要符号链接），因此桌面 exe 构建改用 Web 构建验证；
> 开启开发者模式后可直接 `flutter run -d windows`。
