import 'package:lua_dardo/lua.dart';

/// Result of running a Lua script.
class LuaResult {
  final double? wagerPrice;
  final String? error;

  LuaResult.success(this.wagerPrice) : error = null;
  LuaResult.failure(this.error) : wagerPrice = null;
}

/// Executes Lua scripts with host-provided variables.
class LuaRunner {
  /// Runs [script] with the given input variables and returns the computed wager_price.
  LuaResult run({
    required String script,
    required double betAmount,
    required int numBoards,
  }) {
    if (script.trim().isEmpty) {
      return LuaResult.failure('Script is empty.');
    }

    try {
      final state = LuaState.newState();
      state.openLibs();

      // Inject input globals
      state.pushNumber(betAmount);
      state.setGlobal('bet_amount');

      state.pushInteger(numBoards);
      state.setGlobal('num_boards');

      // Execute the script
      final loadResult = state.loadString(script);
      if (loadResult != ThreadStatus.luaOk) {
        final errorMsg = state.toStr(-1) ?? 'Unknown load error';
        return LuaResult.failure('Syntax error: $errorMsg');
      }

      final callResult = state.pCall(0, 0, 0);
      if (callResult != ThreadStatus.luaOk) {
        final errorMsg = state.toStr(-1) ?? 'Unknown runtime error';
        return LuaResult.failure('Runtime error: $errorMsg');
      }

      // Read output global
      state.getGlobal('wager_price');
      if (state.isNumber(-1)) {
        final result = state.toNumber(-1);
        return LuaResult.success(result);
      } else {
        return LuaResult.failure(
          'Script did not set "wager_price" to a numeric value.',
        );
      }
    } catch (e) {
      return LuaResult.failure('Unexpected error: $e');
    }
  }
}

