import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'home_page.dart';

void main() {
  runApp(const LuaScriptRunnerApp());
}

class LuaScriptRunnerApp extends StatelessWidget {
  const LuaScriptRunnerApp({super.key, this.assetBundle});

  final AssetBundle? assetBundle;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lua Script Runner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: HomePage(assetBundle: assetBundle),
    );
  }
}

