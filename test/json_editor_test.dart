import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_json_editor/flutter_json_editor.dart';

void main() {
  group('formatJson / minifyJson / tryParseJson', () {
    test('格式化為兩格縮排', () {
      expect(
        formatJson('{"a":1,"b":[1,2]}'),
        '{\n  "a": 1,\n  "b": [\n    1,\n    2\n  ]\n}',
      );
    });

    test('壓縮去除空白', () {
      expect(
        minifyJson('{ "a" : 1 , "b" : [ 1 , 2 ] }'),
        '{"a":1,"b":[1,2]}',
      );
    });

    test('無效 JSON 拋 FormatException', () {
      expect(() => formatJson('{'), throwsFormatException);
      expect(() => minifyJson('['), throwsFormatException);
    });

    test('tryParseJson', () {
      expect(tryParseJson('{"a":1}'), {'a': 1});
      expect(tryParseJson('{'), isNull);
    });
  });

  group('tokenizeJson', () {
    test('片段拼接後等於原文', () {
      const text = '{"key":"value","n":1,"b":true,"z":null}';
      final spans = tokenizeJson(text);
      expect(spans.map((s) => s.text).join(), text);
    });

    test('鍵名與字串值不同類', () {
      final spans = tokenizeJson('{"k":"v"}');
      expect(spans.firstWhere((s) => s.text == '"k"').kind, JsonTokenKind.key);
      expect(
        spans.firstWhere((s) => s.text == '"v"').kind,
        JsonTokenKind.string,
      );
    });

    test('數字與字面量', () {
      final spans = tokenizeJson('{"n":12.5,"b":true}');
      expect(
        spans.firstWhere((s) => s.text == '12.5').kind,
        JsonTokenKind.number,
      );
      expect(
        spans.firstWhere((s) => s.text == 'true').kind,
        JsonTokenKind.literal,
      );
    });

    test('明暗主題配色不同', () {
      expect(
        JsonHighlightColors.light.key,
        isNot(JsonHighlightColors.dark.key),
      );
      expect(
        JsonHighlightColors.light.string,
        isNot(JsonHighlightColors.dark.string),
      );
    });
  });

  group('JsonEditorLocalizations.fromLocale', () {
    test('zh 依地區解析繁簡', () {
      expect(
        JsonEditorLocalizations.fromLocale(const Locale('zh', 'TW')).languageCode,
        'zh_TW',
      );
      expect(
        JsonEditorLocalizations.fromLocale(const Locale('zh', 'CN')).languageCode,
        'zh_CN',
      );
    });

    test('其他語言回退英文', () {
      expect(
        JsonEditorLocalizations.fromLocale(const Locale('en')).languageCode,
        'en',
      );
      expect(JsonEditorLocalizations.fromLocale(null).languageCode, 'en');
    });
  });

  group('內建本地化字串', () {
    test('簡中', () {
      const l10n = JsonEditorLocalizationsZhCn();
      expect(l10n.editorTitle, 'JSON 编辑器');
      expect(l10n.modeTree, '树形');
      expect(l10n.format, '格式化');
    });

    test('繁中', () {
      const l10n = JsonEditorLocalizationsZhTw();
      expect(l10n.editorTitle, 'JSON 編輯器');
      expect(l10n.typeObject, '物件');
    });

    test('英文', () {
      const l10n = JsonEditorLocalizationsEn();
      expect(l10n.editorTitle, 'JSON editor');
      expect(l10n.valid, 'Valid JSON');
    });
  });

  group('JsonEditor 樹形模式', () {
    testWidgets('深層巢狀 JSON 不產生橫向溢出', (WidgetTester tester) async {
      // 建立深達 8 層的巢狀物件，重現樹形模式因縮排過深而橫向溢出的情境。
      dynamic deep = 'leaf';
      for (var i = 0; i < 8; i++) {
        deep = <String, dynamic>{'k$i': deep};
      }
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (BuildContext context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () =>
                      showJsonEditor(context, initial: jsonEncode(deep)),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tree'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
