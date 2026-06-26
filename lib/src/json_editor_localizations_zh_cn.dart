import 'json_editor_localizations.dart';

/// 簡體中文（zh_CN）本地化實作。
class JsonEditorLocalizationsZhCn extends JsonEditorLocalizations {
  const JsonEditorLocalizationsZhCn();

  @override
  String get languageCode => 'zh_CN';

  @override
  String get editorTitle => 'JSON 编辑器';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确定';

  @override
  String get modeText => '文本';

  @override
  String get modeTree => '树形';

  @override
  String get format => '格式化';

  @override
  String get valid => '有效 JSON';

  @override
  String get invalid => '无效 JSON';

  @override
  String get addKey => '添加键';

  @override
  String get addItem => '添加项';

  @override
  String get delete => '删除';

  @override
  String get keyLabel => '键';

  @override
  String get typeString => '字符串';

  @override
  String get typeNumber => '数字';

  @override
  String get typeBoolean => '布尔';

  @override
  String get typeNull => '空';

  @override
  String get typeObject => '对象';

  @override
  String get typeArray => '数组';
}
