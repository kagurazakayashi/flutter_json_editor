import 'dart:convert';

/// 格式化（美化）JSON 字串（兩格縮排）；無效 JSON 會拋出 [FormatException]。
String formatJson(String text) =>
    const JsonEncoder.withIndent('  ').convert(jsonDecode(text));

/// 壓縮（去除空白）JSON 字串；無效 JSON 會拋出 [FormatException]。
String minifyJson(String text) => jsonEncode(jsonDecode(text));

/// 嘗試解析 JSON；成功回傳解析結果，失敗回傳 null。
Object? tryParseJson(String text) {
  try {
    return jsonDecode(text);
  } catch (_) {
    return null;
  }
}
