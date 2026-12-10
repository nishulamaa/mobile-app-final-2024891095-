import 'package:flutter/material.dart';
import '../services/shopping_list_storage.dart';

class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    ShoppingListStorage.load().then((_) {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping list'),
        actions: [
          IconButton(
            tooltip: 'Remove checked items',
            icon: const Icon(Icons.cleaning_services_outlined),
            onPressed: () async => ShoppingListStorage.clearChecked(),
          ),
          IconButton(
            tooltip: 'Clear all',
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Clear shopping list?'),
                  content: const Text('All saved ingredients will be removed.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
                  ],
                ),
              );
              if (confirm == true) await ShoppingListStorage.clearAll();
            },
          ),
        ],
      ),
      body: AnimatedBuilder(
        animation: ShoppingListStorage.revision,
        builder: (context, _) {
          final items = ShoppingListStorage.items;
          if (items.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.shopping_basket_outlined, size: 64),
                  SizedBox(height: 12),
                  Text('Your shopping list is empty', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  SizedBox(height: 6),
                  Text('Open a recipe and tap “Add ingredients” to build your list.', textAlign: TextAlign.center),
                ]),
              ),
            );
          }
          final checkedCount = items.where((e) => e.checked).length;
          return Column(children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
              child: Row(children: [
                Expanded(child: Text('${items.length - checkedCount} items left • $checkedCount completed')),
                Text('${(checkedCount / items.length * 100).round()}%'),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: LinearProgressIndicator(value: checkedCount / items.length),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(12),
                itemCount: items.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final item = items[index];
                  return CheckboxListTile(
                    value: item.checked,
                    onChanged: (_) => ShoppingListStorage.toggle(item.name),
                    title: Text(item.name, style: TextStyle(
                      decoration: item.checked ? TextDecoration.lineThrough : null,
                      color: item.checked ? Theme.of(context).disabledColor : null,
                    )),
                    secondary: IconButton(
                      tooltip: 'Remove item',
                      icon: const Icon(Icons.close),
                      onPressed: () => ShoppingListStorage.remove(item.name),
                    ),
                  );
                },
              ),
            ),
          ]);
        },
      ),
    );
  }
}
