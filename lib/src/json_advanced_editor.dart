import 'dart:convert';

import 'package:flutter/material.dart';

/// 進階模式（原始 JSON）摺疊編輯區塊。
///
/// 預設收合，只有宿主需要「相容舊配置／直接編輯原始內容」時才由使用者展開。
/// 展開後提供等寬字型多行文字框、重設與套用按鈕；校驗規則由宿主透過
/// [validator] 注入（回傳 `null` 表示通過，否則回傳要顯示的可讀錯誤訊息），
/// 因此本元件不認識任何業務欄位名，可獨立重複使用於其它 Flutter 專案。
///
/// 用法示例：
/// ```dart
/// JsonAdvancedEditor(
///   title: '進階模式（原始 JSON）',
///   value: currentJson,
///   validator: (raw) => parseErrorOf(raw), // 宿主自行提供
///   onApply: (raw) => setState(() => currentJson = raw),
/// )
/// ```
class JsonAdvancedEditor extends StatefulWidget {
  const JsonAdvancedEditor({
    super.key,
    required this.title,
    required this.value,
    required this.onApply,
    this.description,
    this.hintText,
    this.applyLabel = 'Apply',
    this.resetLabel = 'Reset',
    this.validator,
    this.onInteraction,
    this.initiallyExpanded = false,
  });

  /// 區塊標題（由宿主提供，供本地化）。
  final String title;

  /// 區塊用途說明（可選，由宿主提供，供本地化）。
  final String? description;

  /// 目前生效的原始 JSON 文字；展開或重設時以此回填文字框。
  final String value;

  /// 校驗通過後按下「套用」時回報的新原始 JSON 文字（已去除前後空白）。
  final ValueChanged<String> onApply;

  /// 文字框提示文字（可選）。
  final String? hintText;

  /// 「套用」按鈕文字。
  final String applyLabel;

  /// 「重設」按鈕文字。
  final String resetLabel;

  /// 自訂校驗：回傳 `null` 表示可用；否則回傳要顯示在文字框下方的錯誤訊息。
  ///
  /// 校驗應在宿主端完成（例如檢查是否為 JSON 物件、是否符合業務 schema），
  /// 如此本元件才能保持與業務無關。
  final String? Function(String raw)? validator;

  /// 使用者操作回報（展開／收合／套用／重設），供宿主記錄操作日誌。
  final ValueChanged<String>? onInteraction;

  /// 是否預設展開（預設 `false`，即進階模式預設隱藏）。
  final bool initiallyExpanded;

  @override
  State<JsonAdvancedEditor> createState() => _JsonAdvancedEditorState();
}

class _JsonAdvancedEditorState extends State<JsonAdvancedEditor> {
  late final TextEditingController _controller;
  String? _error;

  /// 文字框內容是否被使用者改過；未被改過時外部 [JsonAdvancedEditor.value]
  /// 變更（例如結構化表單被套用）會同步回填，避免顯示過期內容。
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: _pretty(widget.value));
  }

  @override
  void didUpdateWidget(covariant JsonAdvancedEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value && !_dirty) {
      _controller.text = _pretty(widget.value);
      _error = null;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// 格式化為易讀的縮排 JSON；無法解析時原樣回傳，交由校驗顯示錯誤。
  static String _pretty(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return '';
    try {
      return const JsonEncoder.withIndent('  ').convert(jsonDecode(text));
    } catch (_) {
      return text;
    }
  }

  void _apply() {
    final raw = _controller.text.trim();
    final error = widget.validator?.call(raw);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() => _error = null);
    widget.onApply(raw);
    widget.onInteraction?.call('apply');
  }

  void _reset() {
    _controller.text = _pretty(widget.value);
    _dirty = false;
    setState(() => _error = null);
    widget.onInteraction?.call('reset');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.5),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ExpansionTile(
        key: const ValueKey('json_advanced_editor'),
        initiallyExpanded: widget.initiallyExpanded,
        tilePadding: const EdgeInsets.symmetric(horizontal: 12),
        childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        onExpansionChanged: (expanded) {
          setState(() {
            if (expanded && !_dirty) {
              _controller.text = _pretty(widget.value);
              _error = null;
            }
          });
          widget.onInteraction?.call(expanded ? 'expand' : 'collapse');
        },
        title: Text(
          widget.title,
          style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: widget.description == null
            ? null
            : Text(
                widget.description!,
                style: textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.6),
                ),
              ),
        children: [
          TextField(
            key: const ValueKey('json_advanced_editor_field'),
            controller: _controller,
            minLines: 6,
            maxLines: 12,
            style: const TextStyle(
              fontFamily: 'monospace',
              fontFamilyFallback: ['Consolas', 'Courier New'],
              fontSize: 12.5,
            ),
            decoration: InputDecoration(
              hintText: widget.hintText,
              errorText: _error,
              errorMaxLines: 3,
              border: const OutlineInputBorder(),
              isDense: true,
            ),
            onChanged: (_) {
              _dirty = true;
              if (_error != null) setState(() => _error = null);
            },
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                key: const ValueKey('json_advanced_editor_reset'),
                onPressed: _reset,
                child: Text(widget.resetLabel),
              ),
              const SizedBox(width: 8),
              FilledButton(
                key: const ValueKey('json_advanced_editor_apply'),
                onPressed: _apply,
                child: Text(widget.applyLabel),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
