# flutter_json_editor

一个可复用的 Flutter Package（纯 Dart + Flutter UI，无平台原生代码），提供带
可视化树形视图与高亮文本视图的 JSON 编辑器，以及格式化 / 压缩工具函数和内置本地化。

## 特性

- 两种编辑模式：**文本** 与 **树形**
- 文本模式：等宽字体编辑器，支持 JSON 语法染色与实时有效性检查
- 载入时自动格式化，并提供手动「格式化」按钮
- 确定时返回**压缩后**的 JSON
- 提供 `formatJson` / `minifyJson` / `tryParseJson` 工具函数
- `JsonAdvancedEditor`：可折叠的原始 JSON 编辑区，供宿主实现「高级模式」
  （默认收起、校验逻辑由宿主注入、不包含任何业务字段名，可在任意项目复用）
- 内置英文 / 简体中文 / 繁体中文三套本地化

## 环境要求

- Dart `^3.0.0`
- Flutter `>=3.32.0`

## 安装

```yaml
dependencies:
  flutter_json_editor:
    path: packages/flutter_json_editor   # 或发布后改用版本号
```

## 用法

```dart
import 'package:flutter_json_editor/flutter_json_editor.dart';

// 打开编辑器；返回压缩后的 JSON（取消返回 null）
final minified = await showJsonEditor(
  context,
  initial: '{"a": 1, "b": [2, 3]}',
);

// 工具函数
formatJson('{"a":1}');   // 美化（两格缩进）
minifyJson('{ "a" : 1 }'); // '{"a":1}'
tryParseJson('{');       // null（无效）

// 语法染色控制器（用于独立 TextField）
final controller = JsonHighlightingController();
```

## 本地化

内置英文（`en`）、简体中文（`zh_CN`）、繁体中文（`zh_TW`）三套语言。编辑器会
根据 `MaterialApp` 的环境语系自动选取；如需强制指定，可传入 `localizations`：

```dart
await showJsonEditor(
  context,
  initial: '{}',
  localizations: const JsonEditorLocalizationsZhCn(),
);
```

也可以继承 `JsonEditorLocalizations` 自定义其他语言。

- `README.md` — 英文（en_US）
- `README.zh.md` — 简体中文（zh_CN）
- 源代码注释 — 繁体中文（zh_TW）

## 许可

[Mulan PSL v2](LICENSE)。Copyright (c) 2026 KagurazakaYashi (KagurazakaMiyabi)。
