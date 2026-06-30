/// flutter_json_editor 套件的公開入口。
///
/// 匯出 JSON 編輯器（文本／樹形雙模式）、可折疊的進階模式（原始 JSON）區塊、
/// JSON 格式化／壓縮／解析工具函式、語法染色控制器，以及內建的
/// 英 / 簡中 / 繁中本地化，供任何 Flutter 應用程式使用：
/// ```dart
/// import 'package:flutter_json_editor/flutter_json_editor.dart';
/// ```
library;

export 'src/json_advanced_editor.dart';
export 'src/json_editor.dart';
export 'src/json_editor_localizations.dart';
export 'src/json_editor_localizations_en.dart';
export 'src/json_editor_localizations_zh_cn.dart';
export 'src/json_editor_localizations_zh_tw.dart';
export 'src/json_syntax_highlighter.dart';
export 'src/json_tree_editor.dart';
