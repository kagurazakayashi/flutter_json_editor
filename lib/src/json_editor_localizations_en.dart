import 'json_editor_localizations.dart';

/// 英文（en_US）本地化實作。
class JsonEditorLocalizationsEn extends JsonEditorLocalizations {
  const JsonEditorLocalizationsEn();

  @override
  String get languageCode => 'en';

  @override
  String get editorTitle => 'JSON editor';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'OK';

  @override
  String get modeText => 'Text';

  @override
  String get modeTree => 'Tree';

  @override
  String get format => 'Format';

  @override
  String get valid => 'Valid JSON';

  @override
  String get invalid => 'Invalid JSON';

  @override
  String get addKey => 'Add key';

  @override
  String get addItem => 'Add item';

  @override
  String get delete => 'Delete';

  @override
  String get keyLabel => 'Key';

  @override
  String get typeString => 'String';

  @override
  String get typeNumber => 'Number';

  @override
  String get typeBoolean => 'Boolean';

  @override
  String get typeNull => 'Null';

  @override
  String get typeObject => 'Object';

  @override
  String get typeArray => 'Array';
}
