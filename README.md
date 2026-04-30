# Lua Script Runner

A Flutter desktop application for writing, testing, and running Lua scripts that compute a **wager price** from configurable inputs.

---

## Features

- **Lua editor** — write and run custom Lua scripts with syntax highlighting-friendly monospace display
- **Script templates** — one-click templates for common pricing patterns (simple addon, table-driven addon)
- **Live inputs** — configure `bet_amount` and `num_boards` and instantly see the computed `wager_price`
- **Error display** — runtime and syntax errors are shown inline with a scrollable error panel
- **Lua Cheat Sheet** — built-in reference guide rendered from Markdown, accessible from the editor header

---

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) ≥ 3.10
- Windows (primary target), Linux also supported

### Run

```bash
flutter pub get
flutter run -d windows
```

### Test

```bash
flutter test
```

---

## Project Structure

```
lib/
  main.dart              # App entry point
  home_page.dart         # UI layout and widget composition
  home_page_logic.dart   # State, Lua execution, asset loading (ChangeNotifier)
  lua_runner.dart        # Lua script execution via lua_dardo

assets/
  lua/
    simple_addon.lua     # Template: simple fixed addon price
    addon_table.lua      # Template: table-driven addon pricing
  docs/
    lua-cheat-sheet.md   # Lua quick-reference rendered in-app

test/
  widget_test.dart       # Widget tests with fake asset bundle injection
```

---

## Key Dependencies

| Package | Purpose |
|---|---|
| [`lua_dardo`](https://pub.dev/packages/lua_dardo) | Lua 5.3 interpreter for Dart/Flutter |
| [`flutter_markdown_plus`](https://pub.dev/packages/flutter_markdown_plus) | Renders the Lua cheat sheet as formatted Markdown |

---

## How It Works

1. User enters `bet_amount` and `num_boards` in the left panel
2. User writes or selects a Lua script in the editor
3. The script runs with `bet_amount` and `num_boards` injected as globals
4. The script is expected to set `wager_price` as a numeric global
5. The computed `wager_price` is displayed or any error is shown inline
