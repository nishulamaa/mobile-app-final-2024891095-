import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  final FavoritesStorage _storage = FavoritesStorage();
  late Future<Meal> _future;
  Meal? _meal; // the loaded meal, needed when the heart is tapped
  bool _isFavorite = false;

  @override
  void initState() {
    super.initState();
    _future = _loadMeal();
  }

  // Fetches the meal, then checks whether it is already in favorites.
  Future<Meal> _loadMeal() async {
    final meal = await _api.getMealDetails(widget.mealId);
    bool isFav = false;
    try {
      final favorites = await _storage.loadFavorites();
      isFav = favorites.any((m) => m.id == meal.id);
    } catch (_) {
      // If reading favorites fails, just show an empty heart.
    }
    if (mounted) {
      setState(() {
        _meal = meal;
        _isFavorite = isFav;
      });
    }
    return meal;
  }

  // Adds the meal to favorites, or removes it if it is already there.
  Future<void> _toggleFavorite() async {
    final meal = _meal;
    if (meal == null) return;
    try {
      final favorites = await _storage.loadFavorites();
      if (_isFavorite) {
        favorites.removeWhere((m) => m.id == meal.id);
      } else {
        favorites.add(meal);
      }
      await _storage.saveFavorites(favorites);
      if (!mounted) return;
      setState(() => _isFavorite = !_isFavorite);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isFavorite ? 'Added to favorites' : 'Removed from favorites'),
        duration: const Duration(seconds: 1),
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not update favorites. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipe Details'),
        actions: [
          IconButton(
            tooltip: _isFavorite ? 'Remove from favorites' : 'Add to favorites',
            onPressed: _meal == null ? null : _toggleFavorite,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      body: FutureBuilder<Meal>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Unable to load recipe details.'),
            FilledButton(onPressed: () => setState(() => _future = _loadMeal()), child: const Text('Retry')),
          ]));
          final meal = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              ClipRRect(borderRadius: BorderRadius.circular(16), child: Image.network(meal.imageUrl, height: 230, width: double.infinity, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(height: 180, child: Icon(Icons.restaurant, size: 50)))),
              const SizedBox(height: 16),
              Text(meal.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(spacing: 8, children: [
                if (meal.category.isNotEmpty) Chip(label: Text(meal.category)),
                if (meal.area.isNotEmpty) Chip(label: Text(meal.area)),
              ]),
              const SizedBox(height: 16),
              Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...List.generate(meal.ingredients.length, (i) => ListTile(
                dense: true, leading: const Icon(Icons.check_circle_outline),
                title: Text(meal.ingredients[i]),
                trailing: Text(i < meal.measures.length ? meal.measures[i] : ''),
              )),
              const SizedBox(height: 16),
              Text('Instructions', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(meal.instructions.isEmpty ? 'No instructions available.' : meal.instructions),
            ],
          );
        },
      ),
    );
  }
}