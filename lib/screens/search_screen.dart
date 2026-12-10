import 'dart:async';
import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/meal_card.dart';
import 'meal_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final MealApi _api = MealApi();
  final TextEditingController _controller = TextEditingController();
  Timer? _debounce;
  Future<List<Meal>>? _resultsFuture;
  bool _searched = false;

  void _search(String value) {
    _debounce?.cancel();
    if (value.trim().isEmpty) {
      setState(() {
        _searched = false;
        _resultsFuture = null;
      });
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () {
      if (!mounted) return;
      setState(() {
        _searched = true;
        _resultsFuture = _api.searchMeals(value.trim());
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: TextField(
            controller: _controller,
            onChanged: _search,
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: 'Search meals, e.g. chicken',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _controller.clear();
                  _search('');
                },
              ),
            ),
          ),
        ),
        Expanded(
          child: !_searched
              ? const Center(child: Text('Search for your favorite meals.'))
              : FutureBuilder<List<Meal>>(
                  future: _resultsFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (snapshot.hasError) {
                      return _MessageView(
                        message: 'Search failed. Check your internet connection.',
                        onRetry: () => _search(_controller.text),
                      );
                    }
                    final meals = snapshot.data ?? [];
                    if (meals.isEmpty) {
                      return const Center(child: Text('No meals found. Try another name.'));
                    }
                    return ListView.builder(
                      padding: const EdgeInsets.all(12),
                      itemCount: meals.length,
                      itemBuilder: (context, index) => MealCard(
                        meal: meals[index],
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => MealDetailScreen(mealId: meals[index].id)),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _MessageView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _MessageView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(message),
      const SizedBox(height: 10),
      FilledButton(onPressed: onRetry, child: const Text('Retry')),
    ]),
  );
}
