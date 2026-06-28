import 'package:flutter/material.dart';

/// JSON 語法 token 類型。
enum JsonTokenKind {
  /// 物件的鍵名。
  key,

  /// 字串值。
  string,

  /// 數字。
  number,

  /// 布林值與 null。
  literal,

  /// 其他（標點、空白）。
  other,
}

/// 高亮片段：一段文字及其 token 類型。
class JsonHighlightSpan {
  const JsonHighlightSpan(this.text, this.kind);

  final String text;
  final JsonTokenKind kind;
}

/// JSON 語法高亮配色（依明暗主題切換）。
class JsonHighlightColors {
  const JsonHighlightColors({
    required this.key,
    required this.string,
    required this.number,
    required this.literal,
  });

  final Color key;
  final Color string;
  final Color number;
  final Color literal;

  /// 淺色主題配色（深色字，白底對比充足）。
  static const light = JsonHighlightColors(
    key: Color(0xFF0D47A1),
    string: Color(0xFF1B5E20),
    number: Color(0xFFB34700),
    literal: Color(0xFF6A1B9A),
  );

  /// 深色主題配色（亮色字，深底對比充足）。
  static const dark = JsonHighlightColors(
    key: Color(0xFF82B1FF),
    string: Color(0xFFA5D6A7),
    number: Color(0xFFFFB74D),
    literal: Color(0xFFCE93D8),
  );

  /// 依 token 類型回傳顏色。
  Color colorFor(JsonTokenKind kind) {
    switch (kind) {
      case JsonTokenKind.key:
        return key;
      case JsonTokenKind.string:
        return string;
      case JsonTokenKind.number:
        return number;
      case JsonTokenKind.literal:
        return literal;
      case JsonTokenKind.other:
        return key; // 不應發生（other 不著色）
    }
  }
}

/// 依 JSON 語法把文字切分為高亮片段（純邏輯，可供單元測試）。
///
/// 支援：字串（含跳脫）、數字（含負數／小數／指數）、`true` / `false` / `null`，
/// 以及 `{ } [ ] : ,` 等標點。物件鍵名與字串值以不同 token 類型區分。
List<JsonHighlightSpan> tokenizeJson(String text) {
  final spans = <JsonHighlightSpan>[];
  final n = text.length;
  var i = 0;

  bool isDigit(String c) =>
      c.codeUnitAt(0) >= 0x30 && c.codeUnitAt(0) <= 0x39;

  bool isWhitespace(String c) =>
      c == ' ' || c == '\t' || c == '\n' || c == '\r';

  // 判斷該字串是否為「鍵名」：前一個非空白字元是 { 或 ,。
  bool isKeyAt(int start) {
    var j = start - 1;
    while (j >= 0 && isWhitespace(text[j])) {
      j--;
    }
    return j >= 0 && (text[j] == '{' || text[j] == ',');
  }

  while (i < n) {
    final c = text[i];

    // 字串
    if (c == '"') {
      final start = i;
      i++;
      while (i < n) {
        if (text[i] == '\\') {
          i += 2;
          continue;
        }
        if (text[i] == '"') {
          i++;
          break;
        }
        i++;
      }
      final isKey = isKeyAt(start);
      spans.add(JsonHighlightSpan(
        text.substring(start, i),
        isKey ? JsonTokenKind.key : JsonTokenKind.string,
      ));
      continue;
    }

    // 數字
    if (isDigit(c) || (c == '-' && i + 1 < n && isDigit(text[i + 1]))) {
      final start = i;
      i++;
      while (i < n &&
          (isDigit(text[i]) ||
              text[i] == '.' ||
              text[i] == 'e' ||
              text[i] == 'E' ||
              text[i] == '+' ||
              text[i] == '-')) {
        i++;
      }
      spans.add(JsonHighlightSpan(
        text.substring(start, i),
        JsonTokenKind.number,
      ));
      continue;
    }

    // 關鍵字 true / false / null
    if (c == 't' || c == 'f' || c == 'n') {
      String? matched;
      for (final kw in const ['true', 'false', 'null']) {
        if (i + kw.length <= n && text.substring(i, i + kw.length) == kw) {
          matched = kw;
          break;
        }
      }
      if (matched != null) {
        spans.add(JsonHighlightSpan(matched, JsonTokenKind.literal));
        i += matched.length;
        continue;
      }
    }

    // 其他（標點、空白）
    spans.add(JsonHighlightSpan(c, JsonTokenKind.other));
    i++;
  }

  return spans;
}

/// 把高亮片段組合成 [TextSpan]（以 [base] 為基礎樣式，依 [colors] 著色）。
TextSpan buildJsonTextSpan(
  String text,
  TextStyle base, {
  JsonHighlightColors colors = JsonHighlightColors.light,
}) {
  final children = <TextSpan>[];
  for (final s in tokenizeJson(text)) {
    if (s.kind == JsonTokenKind.other) {
      children.add(TextSpan(text: s.text));
    } else {
      children.add(TextSpan(
        text: s.text,
        style: TextStyle(color: colors.colorFor(s.kind)),
      ));
    }
  }
  return TextSpan(style: base, children: children);
}

/// 支援 JSON 語法染色的文字控制器：可強制指定配色，否則依主題明暗自動選取。
class JsonHighlightingController extends TextEditingController {
  JsonHighlightingController({super.text, this.colors});

  /// 強制使用的配色；null 時依主題明暗自動選取。
  final JsonHighlightColors? colors;

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    final c = colors ??
        (Theme.of(context).brightness == Brightness.dark
            ? JsonHighlightColors.dark
            : JsonHighlightColors.light);
    return buildJsonTextSpan(
      text,
      style ?? const TextStyle(),
      colors: c,
    );
  }
}
