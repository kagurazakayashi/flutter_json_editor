import 'dart:convert';

import 'package:flutter/material.dart';

import 'json_editor_localizations.dart';
import 'json_syntax_highlighter.dart';
import 'json_tree_editor.dart';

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

/// 計算 JSON 值的最大巢狀深度（純量與空容器視為 1）。
int _maxJsonDepth(dynamic value) {
  if (value is Map) {
    var deepest = 0;
    for (final child in value.values) {
      final d = _maxJsonDepth(child);
      if (d > deepest) deepest = d;
    }
    return deepest + 1;
  }
  if (value is List) {
    var deepest = 0;
    for (final child in value) {
      final d = _maxJsonDepth(child);
      if (d > deepest) deepest = d;
    }
    return deepest + 1;
  }
  return 1;
}

/// 便捷函式：開啟 JSON 編輯器對話框，確定時回傳壓縮後的 JSON 字串（取消回傳 null）。
Future<String?> showJsonEditor(
  BuildContext context, {
  String initial = '',
  String? title,
  JsonEditorLocalizations? localizations,
}) {
  return showDialog<String>(
    context: context,
    builder: (_) => JsonEditor(
      initial: initial,
      title: title,
      localizations: localizations,
    ),
  );
}

/// JSON 編輯器：可在「文本」與「樹形」兩種模式下編輯 JSON。
///
/// - 文本模式：等寬字型 + JSON 語法染色 + 有效性檢查；載入時自動格式化，
///   亦提供手動「格式化」按鈕。
/// - 樹形模式：以可展開的樹狀結構編輯。
///
/// 確定時以 [Navigator.pop] 回傳**壓縮後**的 JSON 字串（無效則不關閉）。
class JsonEditor extends StatefulWidget {
  const JsonEditor({super.key, this.initial = '', this.title, this.localizations});

  /// 初始 JSON 字串（可為空）。
  final String initial;

  /// 對話框標題（可選）。
  final String? title;

  /// 可選的本地化覆寫；null 時依環境語系自動選取。
  final JsonEditorLocalizations? localizations;

  @override
  State<JsonEditor> createState() => _JsonEditorState();
}

enum _JsonMode { text, tree }

class _JsonEditorState extends State<JsonEditor> {
  _JsonMode _mode = _JsonMode.text;
  late final JsonHighlightingController _textCtrl;
  dynamic _treeValue;

  /// 樹形模式的縱向／橫向捲動控制器（供雙向捲軸使用）。
  final ScrollController _treeVScroll = ScrollController();
  final ScrollController _treeHScroll = ScrollController();

  @override
  void initState() {
    super.initState();
    final parsed = tryParseJson(widget.initial);
    _treeValue = parsed;
    // 載入時自動格式化（僅當初始字串為有效 JSON）。
    _textCtrl = JsonHighlightingController(
      text: parsed == null ? widget.initial : formatJson(widget.initial),
      colors: JsonHighlightColors.dark,
    );
  }

  @override
  void dispose() {
    _textCtrl.dispose();
    _treeVScroll.dispose();
    _treeHScroll.dispose();
    super.dispose();
  }

  /// 文字模式內容的錯誤訊息（null 表示有效）。
  String? get _textError {
    try {
      jsonDecode(_textCtrl.text);
      return null;
    } on FormatException catch (e) {
      return e.message;
    } catch (_) {
      return null;
    }
  }

  void _switchMode(_JsonMode mode) {
    if (mode == _mode) return;
    if (mode == _JsonMode.tree) {
      final parsed = tryParseJson(_textCtrl.text);
      if (parsed == null) {
        _showInvalid();
        return;
      }
      setState(() {
        _treeValue = parsed;
        _mode = mode;
      });
    } else {
      setState(() {
        _textCtrl.text = formatJson(jsonEncode(_treeValue ?? {}));
        _mode = mode;
      });
    }
  }

  void _format() {
    final parsed = tryParseJson(_textCtrl.text);
    if (parsed == null) {
      _showInvalid();
      return;
    }
    setState(() {
      _textCtrl.text = formatJson(_textCtrl.text);
      _treeValue = parsed;
    });
  }

  void _showInvalid() {
    final l10n = widget.localizations ?? JsonEditorLocalizations.of(context);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.invalid)));
  }

  void _confirm() {
    if (_mode == _JsonMode.text) {
      final parsed = tryParseJson(_textCtrl.text);
      if (parsed == null) {
        _showInvalid();
        return;
      }
      Navigator.of(context).pop(jsonEncode(parsed));
    } else {
      Navigator.of(context).pop(jsonEncode(_treeValue ?? {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.localizations ?? JsonEditorLocalizations.of(context);
    return AlertDialog(
      title: Text(widget.title ?? l10n.editorTitle),
      content: SizedBox(
        width: 560,
        height: 440,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<_JsonMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: _JsonMode.text, label: Text(l10n.modeText)),
                ButtonSegment(value: _JsonMode.tree, label: Text(l10n.modeTree)),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => _switchMode(s.first),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: _mode == _JsonMode.text
                  ? _buildTextMode(l10n)
                  : _buildTreeMode(l10n),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _confirm,
          child: Text(l10n.confirm),
        ),
      ],
    );
  }

  Widget _buildTextMode(JsonEditorLocalizations l10n) {
    final err = _textError;
    final ok = err == null;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final okColor = dark ? Colors.green.shade300 : Colors.green.shade700;
    final errColor = dark ? Colors.red.shade300 : Colors.red.shade700;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            TextButton.icon(
              onPressed: _format,
              icon: const Icon(Icons.format_align_left, size: 18),
              label: Text(l10n.format),
            ),
            const Spacer(),
            Icon(
              ok ? Icons.check_circle : Icons.error,
              size: 16,
              color: ok ? okColor : errColor,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                ok ? l10n.valid : '${l10n.invalid}: $err',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: ok ? okColor : errColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Expanded(
          child: TextField(
            controller: _textCtrl,
            maxLines: null,
            expands: true,
            textAlignVertical: TextAlignVertical.top,
            cursorColor: const Color(0xFFE0E0E0),
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 13,
              color: Color(0xFFE0E0E0),
            ),
            decoration: const InputDecoration(
              filled: true,
              fillColor: Color(0xFF1E1E1E),
              border: OutlineInputBorder(),
              contentPadding: EdgeInsets.all(8),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTreeMode(JsonEditorLocalizations l10n) {
    // 子項改於新行靠前端展開，逐層縮排約 12px；這裡以每層 12px 預留，
    // 確保容器標題列的型別選單／新增鍵不會因可用寬度過小而橫向溢出。
    // 至少維持對話框寬度 560，淺層巢狀不產生多餘的橫向捲動。
    final depth = _maxJsonDepth(_treeValue ?? {});
    final minWidth = 500.0 + (depth - 1) * 12.0;
    final contentWidth = minWidth < 560.0 ? 560.0 : minWidth;
    return Scrollbar(
      controller: _treeVScroll,
      thumbVisibility: true,
      child: SingleChildScrollView(
        controller: _treeVScroll,
        scrollDirection: Axis.vertical,
        child: Scrollbar(
          controller: _treeHScroll,
          thumbVisibility: true,
          scrollbarOrientation: ScrollbarOrientation.bottom,
          child: SingleChildScrollView(
            controller: _treeHScroll,
            scrollDirection: Axis.horizontal,
            child: SizedBox(
              width: contentWidth,
              child: JsonTreeEditor(
                value: _treeValue ?? {},
                onChanged: (v) => setState(() => _treeValue = v),
                localizations: widget.localizations,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
