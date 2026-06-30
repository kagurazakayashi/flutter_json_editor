import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_json_editor/flutter_json_editor.dart';

/// 以最小 MaterialApp 外殼掛載，不依賴宿主的 l10n 或業務型別。
Widget _host(Widget child) {
  return MaterialApp(home: Scaffold(body: SingleChildScrollView(child: child)));
}

void main() {
  group('JsonAdvancedEditor', () {
    testWidgets('預設折疊：只有標題與說明，沒有可編輯文字框', (WidgetTester tester) async {
      await tester.pumpWidget(
        _host(
          JsonAdvancedEditor(
            title: 'Advanced',
            description: 'Edit raw JSON',
            value: '{"a":1}',
            onApply: (_) {},
          ),
        ),
      );

      expect(find.text('Advanced'), findsOneWidget);
      expect(find.text('Edit raw JSON'), findsOneWidget);
      // 折疊時內容區完全不建構 → 不可編輯（只讀語義）
      expect(find.byKey(const ValueKey('json_advanced_editor_field')),
          findsNothing);
      expect(find.byKey(const ValueKey('json_advanced_editor_apply')),
          findsNothing);
      expect(find.byKey(const ValueKey('json_advanced_editor_reset')),
          findsNothing);
    });

    testWidgets('展開後顯示格式化 JSON 與按鈕，並回報 expand/collapse',
        (WidgetTester tester) async {
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(
          JsonAdvancedEditor(
            title: 'Advanced',
            value: '{"a":1,"b":[1,2]}',
            applyLabel: 'Apply',
            resetLabel: 'Reset',
            onApply: (_) {},
            onInteraction: events.add,
          ),
        ),
      );

      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();

      expect(find.byKey(const ValueKey('json_advanced_editor_field')),
          findsOneWidget);
      expect(find.text('Apply'), findsOneWidget);
      expect(find.text('Reset'), findsOneWidget);
      // 展開時格式化為縮排 JSON
      expect(
        tester
            .widget<TextField>(
                find.byKey(const ValueKey('json_advanced_editor_field')))
            .controller
            ?.text,
        const JsonEncoder.withIndent('  ').convert(jsonDecode('{"a":1,"b":[1,2]}')),
      );
      expect(events, <String>['expand']);

      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();
      expect(events, <String>['expand', 'collapse']);
    });

    testWidgets('validator 錯誤以可讀文字顯示，不裸拋 JSON', (WidgetTester tester) async {
      String? applied;
      await tester.pumpWidget(
        _host(
          JsonAdvancedEditor(
            title: 'Advanced',
            value: '{"a":1}',
            validator: (raw) =>
                raw.contains('"a"') ? null : '必須是包含 a 的 JSON 物件',
            onApply: (raw) => applied = raw,
          ),
        ),
      );
      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('json_advanced_editor_field')),
        '{"b":2}',
      );
      await tester.tap(find.byKey(const ValueKey('json_advanced_editor_apply')));
      await tester.pumpAndSettle();

      expect(find.text('必須是包含 a 的 JSON 物件'), findsOneWidget);
      expect(applied, isNull);
      expect(tester.takeException(), isNull);
    });

    testWidgets('校驗通過回報 trim 後文字；重設回到外部值', (WidgetTester tester) async {
      final List<String> applied = <String>[];
      final List<String> events = <String>[];
      await tester.pumpWidget(
        _host(
          JsonAdvancedEditor(
            title: 'Advanced',
            value: '{"a":1}',
            validator: (raw) {
              try {
                jsonDecode(raw);
                return null;
              } catch (_) {
                return 'JSON 格式不正確';
              }
            },
            onApply: applied.add,
            onInteraction: events.add,
          ),
        ),
      );
      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.byKey(const ValueKey('json_advanced_editor_field')),
        '  {"a":2}  ',
      );
      await tester.tap(find.byKey(const ValueKey('json_advanced_editor_apply')));
      await tester.pumpAndSettle();

      expect(applied.single, '{"a":2}');
      expect(events, <String>['expand', 'apply']);

      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextField>(
                find.byKey(const ValueKey('json_advanced_editor_field')))
            .controller
            ?.text,
        contains('"a": 1'),
      );
      expect(events.last, 'reset');
    });

    testWidgets('外部 value 改變且使用者未編輯時同步回填', (WidgetTester tester) async {
      String value = '{"a":1}';
      late StateSetter setOuter;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                setOuter = setState;
                return JsonAdvancedEditor(
                  title: 'Advanced',
                  value: value,
                  onApply: (_) {},
                );
              },
            ),
          ),
        ),
      );
      await tester.tap(find.text('Advanced'));
      await tester.pumpAndSettle();

      setOuter(() => value = '{"b":2}');
      await tester.pumpAndSettle();
      final TextField field = tester.widget<TextField>(
        find.byKey(const ValueKey('json_advanced_editor_field')),
      );
      expect(field.controller?.text, contains('"b": 2'));
    });
  });
}
