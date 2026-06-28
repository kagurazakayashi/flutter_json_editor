import 'package:flutter/material.dart';

import 'json_editor_localizations.dart';

/// 可讀的文字顏色：依主題明暗回傳高對比的黑／白（不依賴主題的預設文字色，
/// 以避免宿主主題把預設文字設成白色而與淺色背景混淆）。
Color _readableTextColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xDEFFFFFF) // 白 87%
      : const Color(0xDD000000); // 黑 87%
}

/// JSON 樹形編輯器：以可展開的樹狀結構視覺化編輯 JSON。
///
/// 物件／陣列可展開、新增、刪除子項；任何節點都可切換型別；
/// 字串／數字值即時回寫，鍵名於提交（Enter）後生效。
/// 每次變更皆透過 [onChanged] 回報完整的根值。
class JsonTreeEditor extends StatefulWidget {
  const JsonTreeEditor({
    super.key,
    required this.value,
    required this.onChanged,
    this.localizations,
  });

  /// 初始 JSON 根值。
  final dynamic value;

  /// 變更回調（回報完整的新根值）。
  final ValueChanged<dynamic> onChanged;

  /// 可選的本地化覆寫；null 時依環境語系自動選取。
  final JsonEditorLocalizations? localizations;

  @override
  State<JsonTreeEditor> createState() => _JsonTreeEditorState();
}

class _JsonTreeEditorState extends State<JsonTreeEditor> {
  late dynamic _root = widget.value;

  /// 已展開的容器（以物件身份為鍵）。
  final Set<Object> _expanded = {};

  void _notify() {
    setState(() {});
    widget.onChanged(_root);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = widget.localizations ?? JsonEditorLocalizations.of(context);
    return DefaultTextStyle(
      style: TextStyle(color: _readableTextColor(context)),
      child: _node(
        _root,
        r'$',
        (v) {
          setState(() => _root = v);
          widget.onChanged(_root);
        },
        l10n,
      ),
    );
  }

  Widget _node(
    dynamic value,
    String path,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    if (value is Map) {
      return _mapNode(value, path, replace, l10n);
    }
    if (value is List) {
      return _listNode(value, path, replace, l10n);
    }
    return _primitiveNode(value, path, replace, l10n);
  }

  // ---------------------------------------------------------------------------
  // 物件節點
  // ---------------------------------------------------------------------------
  Widget _mapNode(
    Map map,
    String path,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    final expanded = _expanded.contains(map);
    final entries = map.entries.toList();
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _expandToggle(expanded, () {
                setState(() {
                  expanded ? _expanded.remove(map) : _expanded.add(map);
                });
              }),
              const Text('{ ', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('${map.length}', style: _countStyle),
              const Text(' }', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              _typeMenu(map, replace, l10n),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  map['key${map.length + 1}'] = null;
                  _notify();
                },
                icon: const Icon(Icons.add, size: 16),
                label: Text(l10n.addKey, style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (expanded)
            for (final e in entries)
              _mapEntryRow(map, e, path, l10n),
        ],
      ),
    );
  }

  Widget _mapEntryRow(
    Map map,
    MapEntry e,
    String path,
    JsonEditorLocalizations l10n,
  ) {
    final childPath = '$path/${e.key}';
    return Padding(
      key: ValueKey('row-$childPath'),
      padding: const EdgeInsets.only(left: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 鍵名（提交後生效）
          Expanded(
            flex: 2,
            child: _EditableTextField(
              key: ValueKey('key-$childPath'),
              initial: '${e.key}',
              decoration: _keyDecoration(l10n.keyLabel),
              onSubmitted: (t) {
                final k = t.trim();
                if (k.isEmpty || k == '${e.key}') return;
                final v = map.remove(e.key);
                map[k] = v;
                _notify();
              },
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            child: Text(':', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          // 值
          Expanded(
            flex: 3,
            child: _node(e.value, childPath, (v) {
              map[e.key] = v;
              _notify();
            }, l10n),
          ),
          IconButton(
            onPressed: () {
              map.remove(e.key);
              _notify();
            },
            tooltip: l10n.delete,
            icon: const Icon(Icons.delete_outline,
                size: 18, color: Color(0xFFD32F2F)),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 陣列節點
  // ---------------------------------------------------------------------------
  Widget _listNode(
    List list,
    String path,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    final expanded = _expanded.contains(list);
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _expandToggle(expanded, () {
                setState(() {
                  expanded ? _expanded.remove(list) : _expanded.add(list);
                });
              }),
              const Text('[ ', style: TextStyle(fontWeight: FontWeight.w600)),
              Text('${list.length}', style: _countStyle),
              const Text(' ]', style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(width: 6),
              _typeMenu(list, replace, l10n),
              const Spacer(),
              TextButton.icon(
                onPressed: () {
                  list.add(null);
                  _notify();
                },
                icon: const Icon(Icons.add, size: 16),
                label: Text(l10n.addItem, style: const TextStyle(fontSize: 12)),
              ),
            ],
          ),
          if (expanded)
            for (int i = 0; i < list.length; i++)
              Padding(
                key: ValueKey('$path/$i'),
                padding: const EdgeInsets.only(left: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Text('$i', style: _countStyle),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _node(list[i], '$path/$i', (v) {
                        list[i] = v;
                        _notify();
                      }, l10n),
                    ),
                    IconButton(
                      onPressed: () {
                        list.removeAt(i);
                        _notify();
                      },
                      tooltip: l10n.delete,
                      icon: const Icon(Icons.delete_outline,
                          size: 18, color: Color(0xFFD32F2F)),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 基本型別節點
  // ---------------------------------------------------------------------------
  Widget _primitiveNode(
    dynamic value,
    String path,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    return Padding(
      key: ValueKey(path),
      padding: const EdgeInsets.only(left: 8),
      child: Row(
        children: [
          _typeMenu(value, replace, l10n),
          const SizedBox(width: 6),
          if (value is bool)
            DropdownButton<bool>(
              value: value,
              isDense: true,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: true, child: Text('true')),
                DropdownMenuItem(value: false, child: Text('false')),
              ],
              onChanged: (v) {
                if (v != null) replace(v);
              },
            )
          else if (value is String)
            Expanded(
              child: _EditableTextField(
                key: ValueKey('val-$path'),
                initial: value,
                onChanged: replace,
              ),
            )
          else if (value is num)
            Expanded(
              child: _EditableTextField(
                key: ValueKey('val-$path'),
                initial: '$value',
                isNumber: true,
                onChanged: (t) {
                  final v = _parseNum(t);
                  if (v != null) replace(v);
                },
              ),
            )
          else
            Text('null', style: _countStyle),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 輔助元件
  // ---------------------------------------------------------------------------
  Widget _expandToggle(bool expanded, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Icon(
        expanded ? Icons.expand_more : Icons.chevron_right,
        size: 20,
      ),
    );
  }

  Widget _typeMenu(
    dynamic value,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    final current = _typeOf(value);
    final textColor = _readableTextColor(context);
    return DropdownButton<String>(
      value: current,
      isDense: true,
      underline: const SizedBox.shrink(),
      style: TextStyle(fontSize: 12, color: textColor),
      items: [
        for (final t in const ['object', 'array', 'string', 'number', 'boolean', 'null'])
          DropdownMenuItem(
            value: t,
            child: Text(
              _typeLabel(t, l10n),
              style: TextStyle(color: textColor),
            ),
          ),
      ],
      onChanged: (t) {
        if (t != null && t != current) replace(_defaultForType(t));
      },
    );
  }

  /// 次要文字樣式（不指定顏色，依主題自動取色）。
  static const TextStyle _countStyle = TextStyle(fontSize: 12);

  static InputDecoration _keyDecoration(String label) => InputDecoration(
        isDense: true,
        labelText: label,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      );

  static String _typeOf(dynamic v) {
    if (v is Map) return 'object';
    if (v is List) return 'array';
    if (v is String) return 'string';
    if (v is num) return 'number';
    if (v is bool) return 'boolean';
    return 'null';
  }

  static String _typeLabel(String t, JsonEditorLocalizations l10n) {
    switch (t) {
      case 'object':
        return l10n.typeObject;
      case 'array':
        return l10n.typeArray;
      case 'string':
        return l10n.typeString;
      case 'number':
        return l10n.typeNumber;
      case 'boolean':
        return l10n.typeBoolean;
      default:
        return l10n.typeNull;
    }
  }

  static dynamic _defaultForType(String t) {
    switch (t) {
      case 'object':
        return <String, dynamic>{};
      case 'array':
        return <dynamic>[];
      case 'string':
        return '';
      case 'number':
        return 0;
      case 'boolean':
        return false;
      default:
        return null;
    }
  }

  static num? _parseNum(String t) {
    final s = t.trim();
    if (s.isEmpty) return null;
    final i = int.tryParse(s);
    if (i != null) return i;
    return double.tryParse(s);
  }
}

/// 帶狀態的文字輸入（以 [initial] 初始化，避免重建時跳動游標）。
class _EditableTextField extends StatefulWidget {
  const _EditableTextField({
    super.key,
    required this.initial,
    this.onChanged,
    this.onSubmitted,
    this.isNumber = false,
    this.decoration,
  });

  final String initial;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool isNumber;
  final InputDecoration? decoration;

  @override
  State<_EditableTextField> createState() => _EditableTextFieldState();
}

class _EditableTextFieldState extends State<_EditableTextField> {
  late final TextEditingController _ctrl =
      TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = _readableTextColor(context);
    return TextField(
      controller: _ctrl,
      keyboardType: widget.isNumber ? TextInputType.number : TextInputType.text,
      style: TextStyle(color: textColor),
      decoration: (widget.decoration ?? const InputDecoration(isDense: true))
          .copyWith(labelStyle: TextStyle(color: textColor)),
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
    );
  }
}
