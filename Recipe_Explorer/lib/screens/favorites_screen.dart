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
    final updatedFavorites = _favorites.where((item) => item.id != meal.id).toList();
    setState(() => _favorites = updatedFavorites);
    try {
      await _storage.saveFavorites(updatedFavorites);
    } catch (_) {
      if (!mounted) return;
      await _load();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update saved favorites. Please try again.')),
      );
    }
  }

  @override
  void initState() { super.initState(); _load(); }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading ? const Center(child: CircularProgressIndicator())
      : _favorites.isEmpty ? const Center(child: Text('No favorites saved yet.'))
      : GridView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _favorites.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .82, crossAxisSpacing: 12, mainAxisSpacing: 12),
        itemBuilder: (context, index) {
          final meal = _favorites[index];
          return Stack(children: [
            Positioned.fill(child: MealCard(
              meal: meal,
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meal.id))).then((_) => _load()),
            )),
            Positioned(right: 4, top: 4, child: CircleAvatar(
              backgroundColor: Colors.white,
              child: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.red), onPressed: () => _remove(meal)),
            )),
          ]);
        },
      ),
      floatingActionButton: FloatingActionButton.small(onPressed: _load, child: const Icon(Icons.refresh)),
    );
  }
}
