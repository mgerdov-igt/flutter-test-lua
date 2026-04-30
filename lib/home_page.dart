import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

import 'home_page_logic.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, this.assetBundle});

  final AssetBundle? assetBundle;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late final HomePageLogic _logic;
  final _errorScrollController = ScrollController();

  Future<void> _showLuaCheatSheetDialog() async {
    final cheatSheetContent = await _logic.loadLuaCheatSheet();
    if (!mounted || cheatSheetContent == null) {
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Lua Cheat Sheet'),
        content: SizedBox(
          width: 700,
          height: 500,
          child: Markdown(
            data: cheatSheetContent,
            selectable: true,
            styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(dialogContext)).copyWith(
              code: TextStyle(
                fontFamily: 'monospace',
                fontSize: 12,
                backgroundColor: Colors.grey.shade200,
              ),
              codeblockDecoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(6),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _logic = HomePageLogic(assetBundle: widget.assetBundle);
  }

  @override
  void dispose() {
    _errorScrollController.dispose();
    _logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lua Script Runner'),
        actions: [
          FilledButton.icon(
            onPressed: _logic.runScript,
            icon: const Icon(Icons.play_arrow),
            label: const Text('Run Script'),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: ListenableBuilder(
        listenable: _logic,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            // Left panel: inputs/outputs
            SizedBox(
              width: 280,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Inputs',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _logic.betAmountController,
                    decoration: const InputDecoration(
                      labelText: 'Bet Amount',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.attach_money),
                    ),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[\d.]')),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _logic.numBoardsController,
                    decoration: const InputDecoration(
                      labelText: 'Number of Boards',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.grid_view),
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Output',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Wager Price',
                      border: const OutlineInputBorder(),
                      prefixIcon: const Icon(Icons.calculate),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                    ),
                    controller: _logic.wagerPriceController,
                  ),
                  if (_logic.errorMessage != null) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.error_outline,
                              color: Colors.red.shade700, size: 18),
                          const SizedBox(width: 8),
                          Expanded(
                             child: ConstrainedBox(
                               constraints: const BoxConstraints(maxHeight: 140),
                               child: Scrollbar(
                                 controller: _errorScrollController,
                                 thumbVisibility: true,
                                 child: SingleChildScrollView(
                                   controller: _errorScrollController,
                                   child: Text(
                                     _logic.errorMessage!,
                                     style: TextStyle(
                                       color: Colors.red.shade700,
                                       fontSize: 12,
                                     ),
                                   ),
                                 ),
                               ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 16),
            // Right panel: Lua editor
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      const Text(
                        'Lua Script',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: _showLuaCheatSheetDialog,
                        tooltip: 'Lua Cheat Sheet',
                        icon: const Icon(Icons.menu_book_outlined),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        iconSize: 20,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: TextField(
                      controller: _logic.scriptController,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: 'Enter Lua code here...',
                        filled: true,
                        fillColor: Colors.grey.shade50,
                        contentPadding: const EdgeInsets.all(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Script Templates',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                children: [
                                  FilledButton.tonal(
                                    onPressed: () =>
                                        _logic.loadScriptTemplate(simpleAddonScriptAsset),
                                    child: const Text('Simple Addon'),
                                  ),
                                  FilledButton.tonal(
                                    onPressed: () =>
                                        _logic.loadScriptTemplate(tableAddonScriptAsset),
                                    child: const Text('Addon Table'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              onPressed: _logic.resetScriptToDefault,
                              child: const Text('Clear'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
          ),
        ),
      ),
    );
  }
}
