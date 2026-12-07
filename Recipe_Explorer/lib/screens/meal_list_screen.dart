import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class MealListScreen extends StatefulWidget {
  final String category;
  const MealListScreen({super.key, required this.category});

  @override
  State<MealListScreen> createState() => _MealListScreenState();
}

class _MealListScreenState extends State<MealListScreen> {
  final MealApi _api = MealApi();
  late Future<List<Meal>> _future;

  @override
  void initState() {
    super.initState();
    _future = _api.getMealsByCategory(widget.category);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.category)),
      body: FutureBuilder<List<Meal>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (snapshot.hasError) return Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Could not load meals.'), const SizedBox(height: 10),
            FilledButton(onPressed: () => setState(() => _future = _api.getMealsByCategory(widget.category)), child: const Text('Retry')),
          ]));
          final meals = snapshot.data ?? [];
          if (meals.isEmpty) return const Center(child: Text('No meals found in this category.'));
          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: meals.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: .82, crossAxisSpacing: 12, mainAxisSpacing: 12),
            itemBuilder: (context, index) => MealCard(
              meal: meals[index],
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meals[index].id))),
            ),
          );
        },
      ),
    );
  }
}
