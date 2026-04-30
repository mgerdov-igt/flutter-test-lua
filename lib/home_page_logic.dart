import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'lua_runner.dart';

const String defaultScript = '''-- Example: calculate wager price
-- Available inputs: bet_amount, num_boards
-- You must set: wager_price

wager_price = bet_amount * num_boards
''';

const String simpleAddonScriptAsset = 'assets/lua/simple_addon.lua';
const String tableAddonScriptAsset = 'assets/lua/addon_table.lua';
const String luaCheatSheetAsset = 'assets/docs/lua-cheat-sheet.md';

class HomePageLogic extends ChangeNotifier {
  HomePageLogic({AssetBundle? assetBundle, LuaRunner? luaRunner})
      : _assetBundle = assetBundle ?? rootBundle,
        _luaRunner = luaRunner ?? LuaRunner();

  final AssetBundle _assetBundle;
  final LuaRunner _luaRunner;

  final betAmountController = TextEditingController(text: '10.0');
  final numBoardsController = TextEditingController(text: '1');
  final scriptController = TextEditingController(text: defaultScript);
  final wagerPriceController = TextEditingController();

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  Future<void> loadScriptTemplate(String assetPath) async {
    try {
      final script = await _assetBundle.loadString(assetPath);
      scriptController.text = script;
      _errorMessage = null;
      wagerPriceController.clear();
      notifyListeners();
    } catch (error) {
      _errorMessage = 'Failed to load template: $error';
      wagerPriceController.clear();
      notifyListeners();
    }
  }

  Future<String?> loadLuaCheatSheet() async {
    try {
      return await _assetBundle.loadString(luaCheatSheetAsset);
    } catch (error) {
      _errorMessage = 'Failed to load cheat sheet: $error';
      notifyListeners();
      return null;
    }
  }

  void resetScriptToDefault() {
    scriptController.text = defaultScript;
    _errorMessage = null;
    wagerPriceController.clear();
    notifyListeners();
  }

  void runScript() {
    final betAmount = double.tryParse(betAmountController.text);
    final numBoards = int.tryParse(numBoardsController.text);

    if (betAmount == null) {
      _errorMessage = 'Bet Amount must be a valid number.';
      wagerPriceController.clear();
      notifyListeners();
      return;
    }

    if (numBoards == null || numBoards < 0) {
      _errorMessage = 'Number of Boards must be a valid non-negative integer.';
      wagerPriceController.clear();
      notifyListeners();
      return;
    }

    final result = _luaRunner.run(
      script: scriptController.text,
      betAmount: betAmount,
      numBoards: numBoards,
    );

    if (result.error != null) {
      _errorMessage = result.error;
      wagerPriceController.clear();
    } else {
      _errorMessage = null;
      wagerPriceController.text = result.wagerPrice!.toStringAsFixed(2);
    }

    notifyListeners();
  }

  @override
  void dispose() {
    betAmountController.dispose();
    numBoardsController.dispose();
    scriptController.dispose();
    wagerPriceController.dispose();
    super.dispose();
  }
}

