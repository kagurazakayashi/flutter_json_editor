# flutter_json_editor

A reusable Flutter package (pure Dart + Flutter UI, no platform-native code) that
provides a JSON editor with a visual tree view and a highlighted text view, plus
format / minify helpers and built-in localizations.

## Features

- Two editing modes: **text** and **tree**
- Text mode: monospace editor with JSON syntax highlighting and live validation
- Auto-format on load, plus a manual "Format" button
- Confirm returns the **minified** (compressed) JSON
- `formatJson` / `minifyJson` / `tryParseJson` helpers
- Built-in English / Simplified Chinese / Traditional Chinese localizations

## Requirements

- Dart `^3.0.0`
- Flutter `>=3.32.0`

## Installation

```yaml
dependencies:
  flutter_json_editor:
    path: packages/flutter_json_editor   # or a version once published
```

## Usage

```dart
import 'package:flutter_json_editor/flutter_json_editor.dart';

// Open the editor; returns minified JSON (null if cancelled)
final minified = await showJsonEditor(
  context,
  initial: '{"a": 1, "b": [2, 3]}',
);

// Helpers
formatJson('{"a":1}');   // pretty-printed
minifyJson('{ "a" : 1 }'); // '{"a":1}'
tryParseJson('{');       // null (invalid)

// Highlighting controller (for a standalone TextField)
final controller = JsonHighlightingController();
```

## Localization

Built-in localizations: English (`en`), Simplified Chinese (`zh_CN`) and
Traditional Chinese (`zh_TW`). Resolved automatically from the ambient
`MaterialApp` locale; override via `localizations`:

```dart
await showJsonEditor(
  context,
  initial: '{}',
  localizations: const JsonEditorLocalizationsZhCn(),
);
```

Subclass `JsonEditorLocalizations` for a custom language.

- `README.md` — English (en_US)
- `README.zh.md` — Simplified Chinese (zh_CN)
- Source code comments — Traditional Chinese (zh_TW)

## License

[Mulan PSL v2](LICENSE). Copyright (c) 2026 KagurazakaYashi (KagurazakaMiyabi).
