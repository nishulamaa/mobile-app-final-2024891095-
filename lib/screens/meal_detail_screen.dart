import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';
import '../services/meal_api.dart';
import '../services/shopping_list_storage.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  late Future<Meal> _mealFuture;
  bool _favorite = false;
  bool _favoriteLoaded = false;
  bool _favoriteSaving = false;

  @override
  void initState() {
    super.initState();
    _mealFuture = _api.fetchMealDetails(widget.mealId);
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    await FavoritesStorage.loadFavorites();
    if (!mounted) return;
    setState(() {
      _favorite = FavoritesStorage.isFavorite(widget.mealId);
      _favoriteLoaded = true;
    });
  }

  Future<void> _toggleFavorite(Meal meal) async {
    if (_favoriteSaving) return;
    setState(() => _favoriteSaving = true);
    try {
      await FavoritesStorage.toggleFavorite(meal);
      if (!mounted) return;
      setState(() {
        _favorite = FavoritesStorage.isFavorite(meal.id);
        _favoriteLoaded = true;
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(_favorite ? 'Added to favorites' : 'Removed from favorites'),
          duration: const Duration(seconds: 1),
        ));
    } finally {
      if (mounted) setState(() => _favoriteSaving = false);
    }
  }

  void _retry() {
    setState(() => _mealFuture = _api.fetchMealDetails(widget.mealId));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe details')),
      body: FutureBuilder<Meal>(
        future: _mealFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(snapshot.error?.toString() ?? 'Recipe not found.'),
                const SizedBox(height: 12),
                FilledButton(onPressed: _retry, child: const Text('Retry')),
              ]),
            );
          }
          final meal = snapshot.data!;
          return _buildDetails(meal);
        },
      ),
    );
  }

  void _showCookingMode(Meal meal) {
    final steps = meal.instructions
        .split(RegExp(r'\n+|(?<=[.!?])\s+(?=[A-Z0-9])'))
        .map((step) => step.trim())
        .where((step) => step.isNotEmpty)
        .toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _CookingModeContent(
        mealName: meal.name,
        steps: steps.isEmpty ? ['No cooking instructions are available.'] : steps,
      ),
    );
  }

  Widget _buildDetails(Meal meal) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        Hero(
          tag: 'meal-${meal.id}',
          child: Image.network(
            meal.imageUrl,
            height: 250,
            width: double.infinity,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const SizedBox(height: 200, child: Icon(Icons.restaurant, size: 64)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: Text(meal.name, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold))),
              IconButton(
                tooltip: _favorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(
                  _favorite ? Icons.favorite : Icons.favorite_border,
                  color: _favorite ? Colors.red : Colors.grey,
                  size: 30,
                ),
                onPressed: _favoriteLoaded && !_favoriteSaving ? () => _toggleFavorite(meal) : null,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text('${meal.category}  •  ${meal.area}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 4),
          child: Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: meal.ingredients.isEmpty ? null : () async {
                  await ShoppingListStorage.addAll(meal.ingredients);
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ingredients added to your shopping list')),
                  );
                },
                icon: const Icon(Icons.shopping_cart_outlined),
                label: const Text('Add ingredients'),
              ),
              OutlinedButton.icon(
                onPressed: () => _showCookingMode(meal),
                icon: const Icon(Icons.play_circle_outline),
                label: const Text('Cooking mode'),
              ),
              IconButton(
                tooltip: 'Copy recipe',
                onPressed: () async {
                  final text = '${meal.name}\n\nIngredients:\n${meal.ingredients.join('\n')}\n\nInstructions:\n${meal.instructions}';
                  await Clipboard.setData(ClipboardData(text: text));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Recipe copied to clipboard')),
                  );
                },
                icon: const Icon(Icons.copy_outlined),
              ),
            ],
          ),
        ),
        _SectionTitle('Ingredients'),
        ...meal.ingredients.map((ingredient) => ListTile(
          dense: true,
          leading: const Icon(Icons.check_circle_outline, size: 20),
          title: Text(ingredient),
        )),
        _SectionTitle('Cooking instructions'),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18),
          child: Text(meal.instructions.isEmpty ? 'No instructions available.' : meal.instructions, style: const TextStyle(height: 1.55)),
        ),
      ],
    );
  }

}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(18, 22, 18, 8),
    child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
  );
}


class _CookingModeContent extends StatefulWidget {
  final String mealName;
  final List<String> steps;
  const _CookingModeContent({required this.mealName, required this.steps});

  @override
  State<_CookingModeContent> createState() => _CookingModeContentState();
}

class _CookingModeContentState extends State<_CookingModeContent> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final total = widget.steps.length;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(24, 8, 24, 24 + MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.52,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Cooking mode', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(widget.mealName, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 18),
              LinearProgressIndicator(value: (_step + 1) / total),
              const SizedBox(height: 10),
              Text('Step ${_step + 1} of $total', style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 14),
              Expanded(
                child: SingleChildScrollView(
                  child: Text(widget.steps[_step], style: Theme.of(context).textTheme.titleMedium?.copyWith(height: 1.55)),
                ),
              ),
              Row(children: [
                OutlinedButton.icon(
                  onPressed: _step == 0 ? null : () => setState(() => _step--),
                  icon: const Icon(Icons.arrow_back),
                  label: const Text('Previous'),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _step == total - 1 ? () => Navigator.pop(context) : () => setState(() => _step++),
                  icon: Icon(_step == total - 1 ? Icons.check : Icons.arrow_forward),
                  label: Text(_step == total - 1 ? 'Finish' : 'Next'),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}
