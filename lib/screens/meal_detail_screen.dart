import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';

class MealDetailScreen extends StatefulWidget {
  final String mealId;
  const MealDetailScreen({super.key, required this.mealId});

  @override
  State<MealDetailScreen> createState() => _MealDetailScreenState();
}

class _MealDetailScreenState extends State<MealDetailScreen> {
  final MealApi _api = MealApi();
  late Future<Meal> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getMealDetails(widget.mealId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Recipe Details')),
      body: FutureBuilder<Meal>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Unable to load recipe details.'),
            FilledButton(onPressed: () => setState(() => _future = _api.getMealDetails(widget.mealId)), child: const Text('Retry')),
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
