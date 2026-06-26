import 'json_editor_localizations.dart';

/// 繁體中文（zh_TW）本地化實作。
class JsonEditorLocalizationsZhTw extends JsonEditorLocalizations {
  const JsonEditorLocalizationsZhTw();

  @override
  String get languageCode => 'zh_TW';

  @override
  String get editorTitle => 'JSON 編輯器';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '確定';

  @override
  String get modeText => '文本';

  @override
  String get modeTree => '樹形';

  @override
  String get format => '格式化';

  @override
  String get valid => '有效 JSON';

  @override
  String get invalid => '無效 JSON';

  @override
  String get addKey => '新增鍵';

  @override
  String get addItem => '新增項';

  @override
  String get delete => '刪除';

  @override
  String get keyLabel => '鍵';

  @override
  String get typeString => '字串';

  @override
  String get typeNumber => '數字';

  @override
  String get typeBoolean => '布林';

  @override
  String get typeNull => '空';

  @override
  String get typeObject => '物件';

  @override
  String get typeArray => '陣列';
}
