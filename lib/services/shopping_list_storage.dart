import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShoppingItem {
  final String name;
  final bool checked;
  const ShoppingItem(this.name, {this.checked = false});
  Map<String, dynamic> toJson() => {'name': name, 'checked': checked};
  factory ShoppingItem.fromJson(Map<String, dynamic> json) =>
      ShoppingItem((json['name'] ?? '').toString(), checked: json['checked'] == true);
}

class ShoppingListStorage {
  static const _key = 'recipe_shopping_list_v1';
  static final ValueNotifier<int> revision = ValueNotifier<int>(0);
  static final List<ShoppingItem> _items = [];
  static bool _loaded = false;
  static Future<void>? _loading;

  static List<ShoppingItem> get items => List.unmodifiable(_items);

  static Future<void> load() async {
    if (_loaded) return;
    if (_loading != null) return _loading!;
    _loading = _load();
    try { await _loading; } finally { _loading = null; }
  }

  static Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? [];
    _items
      ..clear()
      ..addAll(raw.map((value) {
        try { return ShoppingItem.fromJson(jsonDecode(value) as Map<String, dynamic>); }
        catch (_) { return const ShoppingItem(''); }
      }).where((item) => item.name.trim().isNotEmpty));
    _loaded = true;
    revision.value++;
  }

  static Future<void> addAll(Iterable<String> names) async {
    await load();
    final existing = _items.map((e) => e.name.toLowerCase()).toSet();
    for (final raw in names) {
      final name = raw.trim();
      if (name.isNotEmpty && existing.add(name.toLowerCase())) {
        _items.add(ShoppingItem(name));
      }
    }
    await _save();
  }

  static Future<void> toggle(String name) async {
    await load();
    final index = _items.indexWhere((item) => item.name == name);
    if (index >= 0) {
      final old = _items[index];
      _items[index] = ShoppingItem(old.name, checked: !old.checked);
      await _save();
    }
  }

  static Future<void> remove(String name) async {
    await load();
    _items.removeWhere((item) => item.name == name);
    await _save();
  }

  static Future<void> clearChecked() async {
    await load();
    _items.removeWhere((item) => item.checked);
    await _save();
  }

  static Future<void> clearAll() async {
    await load();
    _items.clear();
    await _save();
  }

  static Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, _items.map((e) => jsonEncode(e.toJson())).toList());
    revision.value++;
  }
}
