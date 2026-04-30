import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lua_script_runner/main.dart';

class _FakeAssetBundle extends CachingAssetBundle {
  _FakeAssetBundle(this._assets);

  final Map<String, String> _assets;

  @override
  Future<ByteData> load(String key) async {
    final content = _assets[key];
    if (content == null) {
      throw FlutterError('Missing asset: $key');
    }

    final bytes = Uint8List.fromList(utf8.encode(content));
    return ByteData.sublistView(bytes);
  }
}

const _simpleAddonScript = 'addon_price = 3\n'
    'wager_price = bet_amount * num_boards + addon_price\n';

const _tableAddonScript = 'addons = {\n'
    '  [0] = 2.0,\n'
    '  [1] = 3.0,\n'
    '  [2] = 4.0\n'
    '}\n\n'
    'function getAddonPrice(type)\n'
    ' return addons[type] or 0\n'
    'end\n\n'
    'function calcWagerPrice()\n'
    '  return bet_amount * num_boards + getAddonPrice(1)\n'
    'end\n\n'
    'wager_price = calcWagerPrice()\n';

const _defaultScript = '-- Example: calculate wager price\n'
    '-- Available inputs: bet_amount, num_boards\n'
    '-- You must set: wager_price\n\n'
    'wager_price = bet_amount * num_boards\n';

const _luaCheatSheet = '# Lua Cheat Sheet (Summary)\n\n## Overview\nLua is lightweight.\n';

final _fakeAssetBundle = _FakeAssetBundle({
  'assets/lua/simple_addon.lua': _simpleAddonScript,
  'assets/lua/addon_table.lua': _tableAddonScript,
  'assets/docs/lua-cheat-sheet.md': _luaCheatSheet,
});

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(LuaScriptRunnerApp(assetBundle: _fakeAssetBundle));
    expect(find.text('Lua Script Runner'), findsOneWidget);
    expect(find.text('Run Script'), findsOneWidget);
    expect(find.text('Script Templates'), findsOneWidget);
    expect(find.text('Simple Addon'), findsOneWidget);
    expect(find.text('Addon Table'), findsOneWidget);
    expect(find.byTooltip('Lua Cheat Sheet'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
  });

  testWidgets('Template buttons populate the Lua editor',
      (WidgetTester tester) async {
    await tester.pumpWidget(LuaScriptRunnerApp(assetBundle: _fakeAssetBundle));

    Future<String> currentScript() async {
      await tester.pumpAndSettle();
      return tester
          .widgetList<TextField>(find.byType(TextField))
          .last
          .controller!
          .text;
    }

    await tester.tap(find.text('Simple Addon'));
    expect(
      await currentScript(),
      _simpleAddonScript,
    );

    await tester.tap(find.text('Addon Table'));
    expect(
      await currentScript(),
      _tableAddonScript,
    );

    await tester.tap(find.text('Clear'));
    expect(
      await currentScript(),
      _defaultScript,
    );
  });

  testWidgets('Lua cheat sheet tool button opens popup dialog',
      (WidgetTester tester) async {
    await tester.pumpWidget(LuaScriptRunnerApp(assetBundle: _fakeAssetBundle));

    await tester.tap(find.byTooltip('Lua Cheat Sheet'));
    await tester.pumpAndSettle();

    expect(find.text('Lua Cheat Sheet'), findsOneWidget);
    expect(find.text('Lua Cheat Sheet (Summary)'), findsOneWidget);
    expect(find.text('Close'), findsOneWidget);
  });
}

