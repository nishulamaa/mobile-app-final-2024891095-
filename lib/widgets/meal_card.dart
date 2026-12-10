import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/favorites_storage.dart';

class MealCard extends StatefulWidget {
  final Meal meal;
  final VoidCallback onTap;

  const MealCard({
    super.key,
    required this.meal,
    required this.onTap,
  });

  @override
  State<MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<MealCard> {
  bool _saving = false;

  Future<void> _toggleFavorite() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await FavoritesStorage.toggleFavorite(widget.meal);
      if (!mounted) return;
      final saved = FavoritesStorage.isFavorite(widget.meal.id);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
          content: Text(saved ? 'Added to favorites' : 'Removed from favorites'),
          duration: const Duration(seconds: 1),
        ));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: FavoritesStorage.revision,
      builder: (context, _) {
        final favorite = FavoritesStorage.isFavorite(widget.meal.id);
        return Card(
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: widget.onTap,
            child: Row(
              children: [
                Hero(
                  tag: 'meal-${widget.meal.id}',
                  child: SizedBox(
                    width: 104,
                    height: 104,
                    child: Image.network(
                      widget.meal.imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const ColoredBox(
                        color: Color(0xFFE5EEE7),
                        child: Icon(Icons.restaurant, size: 36),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Text(
                      widget.meal.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: favorite ? 'Remove from favorites' : 'Add to favorites',
                  onPressed: _saving ? null : _toggleFavorite,
                  icon: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          favorite ? Icons.favorite : Icons.favorite_border,
                          color: favorite ? Colors.red : Colors.grey,
                        ),
                ),
                const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
