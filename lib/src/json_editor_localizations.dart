import 'package:flutter/widgets.dart';

import 'json_editor_localizations_en.dart';
import 'json_editor_localizations_zh_cn.dart';
import 'json_editor_localizations_zh_tw.dart';

/// JSON 編輯器的本地化字串介面。
///
/// 預設內建英文、簡體中文、繁體中文三套實作；宿主應用可直接透過
/// [JsonEditorLocalizations.of] 依環境語系自動選取，或把自訂實作傳入
/// 編輯器的 [localizations] 參數覆寫。
abstract class JsonEditorLocalizations {
  const JsonEditorLocalizations();

  /// 語言代碼（例如 'en'、'zh_CN'、'zh_TW'）。
  String get languageCode;

  // ---- 對話框 ----
  String get editorTitle;
  String get cancel;
  String get confirm;

  // ---- 模式 ----
  String get modeText;
  String get modeTree;

  // ---- 文字模式 ----
  String get format;
  String get valid;
  String get invalid;

  // ---- 樹形模式 ----
  String get addKey;
  String get addItem;
  String get delete;
  String get keyLabel;
  String get typeString;
  String get typeNumber;
  String get typeBoolean;
  String get typeNull;
  String get typeObject;
  String get typeArray;

  /// 依最近的 [Localizations] 環境語系解析本地化；無環境語系時回退英文。
  static JsonEditorLocalizations of(BuildContext context) {
    return fromLocale(Localizations.maybeLocaleOf(context));
  }

  /// 依 [Locale] 解析本地化：`zh` 依地區／文字腳本回傳繁/簡，其餘回傳英文。
  static JsonEditorLocalizations fromLocale(Locale? locale) {
    final lang = locale?.languageCode;
    if (lang == 'zh') {
      final country = locale?.countryCode ?? '';
      final script = locale?.scriptCode ?? '';
      final isTraditional = country == 'TW' ||
          country == 'HK' ||
          country == 'MO' ||
          script == 'Hant';
      return isTraditional
          ? const JsonEditorLocalizationsZhTw()
          : const JsonEditorLocalizationsZhCn();
    }
    return const JsonEditorLocalizationsEn();
  }
}
