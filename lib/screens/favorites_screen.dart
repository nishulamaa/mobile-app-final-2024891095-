import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  final FavoritesStorage _storage = FavoritesStorage();
  List<Meal> _favorites = [];
  bool _loading = true;

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final items = await _storage.loadFavorites();
      if (mounted) setState(() => _favorites = items);
    } catch (_) {
      if (mounted) setState(() => _favorites = []);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _remove(Meal meal) async {
    setState(() => _favorites.removeWhere((item) => item.id == meal.id));
    await _storage.saveFavorites(_favorites);
  }

  @override
  void initState() { super.initState(); _load(); }

