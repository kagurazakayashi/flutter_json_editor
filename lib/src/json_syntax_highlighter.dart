import 'package:flutter/material.dart';

/// 高亮片段：一段文字及其顏色（null 表示使用預設色）。
class JsonHighlightSpan {
  const JsonHighlightSpan(this.text, this.color);

  final String text;
  final Color? color;
}

/// JSON 語法高亮顏色。
class JsonHighlightColors {
  const JsonHighlightColors._();

  /// 物件的鍵名。
  static const Color key = Color(0xFF1565C0);

  /// 字串值。
  static const Color string = Color(0xFF2E7D32);

  /// 數字。
  static const Color number = Color(0xFFEF6C00);

  /// 布林值與 null。
  static const Color literal = Color(0xFF8E24AA);
}

/// 依 JSON 語法把文字切分為高亮片段（純邏輯，可供單元測試）。
///
/// 支援：字串（含跳脫）、數字（含負數／小數／指數）、`true` / `false` / `null`，
/// 以及 `{ } [ ] : ,` 等標點。物件鍵名與字串值以不同顏色區分。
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
        isKey ? JsonHighlightColors.key : JsonHighlightColors.string,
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
        JsonHighlightColors.number,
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
        spans.add(JsonHighlightSpan(matched, JsonHighlightColors.literal));
        i += matched.length;
        continue;
      }
    }

    // 其他（標點、空白）
    spans.add(JsonHighlightSpan(c, null));
    i++;
  }

  return spans;
}

/// 把高亮片段組合成 [TextSpan]（以 [base] 為基礎樣式）。
TextSpan buildJsonTextSpan(String text, TextStyle base) {
  final children = <TextSpan>[];
  for (final s in tokenizeJson(text)) {
    children.add(TextSpan(
      text: s.text,
      style: s.color == null ? null : TextStyle(color: s.color),
    ));
  }
  return TextSpan(style: base, children: children);
}

/// 支援 JSON 語法染色的文字控制器：直接交給 [TextField] 使用即可。
class JsonHighlightingController extends TextEditingController {
  JsonHighlightingController({super.text});

  @override
  TextSpan buildTextSpan({
    required BuildContext context,
    TextStyle? style,
    required bool withComposing,
  }) {
    return buildJsonTextSpan(text, style ?? const TextStyle());
  }
}
