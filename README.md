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
- `JsonAdvancedEditor`: a collapsible raw-JSON area for host apps that need an
  "advanced mode" — collapsed by default, host-supplied validation, no business
  field names, so it can be reused in any project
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

// Collapsible advanced-mode block: keep the structured form as the default and
// let power users edit the raw JSON only when they expand it.
JsonAdvancedEditor(
  title: 'Advanced mode',
  value: currentJson,
  validator: (raw) => raw.trim().isEmpty ? 'Content is required' : null,
  onApply: (raw) => setState(() => currentJson = raw),
);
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
