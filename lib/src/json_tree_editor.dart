import 'package:flutter/material.dart';

import 'json_editor_localizations.dart';

/// 可讀的文字顏色：依主題明暗回傳高對比的黑／白（不依賴主題的預設文字色，
/// 以避免宿主主題把預設文字設成白色而與淺色背景混淆）。
Color _readableTextColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0xDEFFFFFF) // 白 87%
      : const Color(0xDD000000); // 黑 87%
}

/// 引導豎線顏色：依主題明暗取低對比的半透明色，避免與背景混淆。
Color _guideColor(BuildContext context) {
  return Theme.of(context).brightness == Brightness.dark
      ? const Color(0x3DFFFFFF) // 白 24%
      : const Color(0x33000000); // 黑 20%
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

  /// 根節點：標題與子項一併渲染。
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

  /// 節點標題列（不含子項）：純量回傳完整值顯示，容器僅回傳標題列。
  Widget _nodeHeader(
    dynamic value,
    String path,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    if (value is Map) {
      return _mapHeader(value, replace, l10n);
    }
    if (value is List) {
      return _listHeader(value, replace, l10n);
    }
    return _primitiveNode(value, path, replace, l10n);
  }

  /// 節點子項：容器展開時於新行靠前端展開（而非就地縮排），純量回傳 null。
  Widget? _nodeChildren(
    dynamic value,
    String path,
    JsonEditorLocalizations l10n,
  ) {
    if (value is Map) {
      if (!_expanded.contains(value)) return null;
      return _mapChildren(value, path, l10n);
    }
    if (value is List) {
      if (!_expanded.contains(value)) return null;
      return _listChildren(value, path, l10n);
    }
    return null;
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
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _mapHeader(map, replace, l10n),
          if (_expanded.contains(map)) _withGuide(_mapChildren(map, path, l10n)),
        ],
      ),
    );
  }

  /// 物件標題列：展開切換 + 括號 + 計數 + 型別選單 + 新增鍵。
  Widget _mapHeader(
    Map map,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    final expanded = _expanded.contains(map);
    return Row(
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
    );
  }

  /// 物件的子項（鍵值列）。
  Widget _mapChildren(
    Map map,
    String path,
    JsonEditorLocalizations l10n,
  ) {
    final entries = map.entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in entries) _mapEntryRow(map, e, path, l10n),
      ],
    );
  }

  Widget _mapEntryRow(
    Map map,
    MapEntry e,
    String path,
    JsonEditorLocalizations l10n,
  ) {
    final childPath = '$path/${e.key}';
    final value = e.value;
    // 容器值：標題列就地顯示於鍵旁，子項改於下方新行靠前端展開。
    final children = _nodeChildren(value, childPath, l10n);
    return Padding(
      key: ValueKey('row-$childPath'),
      padding: const EdgeInsets.only(left: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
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
              // 值（純量）或容器標題列
              Expanded(
                flex: 3,
                child: _nodeHeader(value, childPath, (v) {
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
          // 容器值的子項：於新行靠前端展開，左緣加引導豎線標示歸屬。
          if (children != null) _withGuide(children),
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
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _listHeader(list, replace, l10n),
          if (_expanded.contains(list)) _withGuide(_listChildren(list, path, l10n)),
        ],
      ),
    );
  }

  /// 陣列標題列：展開切換 + 括號 + 計數 + 型別選單 + 新增項目。
  Widget _listHeader(
    List list,
    ValueChanged<dynamic> replace,
    JsonEditorLocalizations l10n,
  ) {
    final expanded = _expanded.contains(list);
    return Row(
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
    );
  }

  /// 陣列的子項（逐項列）。
  Widget _listChildren(
    List list,
    String path,
    JsonEditorLocalizations l10n,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (int i = 0; i < list.length; i++)
          _listItemRow(list, i, path, l10n),
      ],
    );
  }

  Widget _listItemRow(
    List list,
    int i,
    String path,
    JsonEditorLocalizations l10n,
  ) {
    final value = list[i];
    // 容器值：標題列就地顯示於索引旁，子項改於下方新行靠前端展開。
    final children = _nodeChildren(value, '$path/$i', l10n);
    return Padding(
      key: ValueKey('$path/$i'),
      padding: const EdgeInsets.only(left: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text('$i', style: _countStyle),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _nodeHeader(value, '$path/$i', (v) {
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
          // 容器值的子項：於新行靠前端展開，左緣加引導豎線標示歸屬。
          if (children != null) _withGuide(children),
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
  /// 於子項區塊左緣加上 1px 引導豎線，讓巢狀層級在「靠前端展開」的排版下
  /// 仍能清楚標示歸屬；層層包覆後自然形成級聯的縮排引導線。
  Widget _withGuide(Widget child) {
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: _guideColor(context), width: 1),
        ),
      ),
      child: child,
    );
  }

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
