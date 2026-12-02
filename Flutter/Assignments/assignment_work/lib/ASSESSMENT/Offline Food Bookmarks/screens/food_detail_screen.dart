import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/models/food_item.dart';
import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/services/bookmark_service.dart';
import 'package:flutter/material.dart';

class FoodDetailScreen extends StatefulWidget {
  const FoodDetailScreen({super.key});

  @override
  State<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends State<FoodDetailScreen> {
  final BookmarkService _service = BookmarkService();

  bool _isBookmarked = false;
  bool _isLoading = true;

  late FoodItem food;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    food = ModalRoute.of(context)!.settings.arguments as FoodItem;
    _checkBookmark();
  }

  Future<void> _checkBookmark() async {
    try {
      final result = await _service.isBookmarked(food.name);

      if (!mounted) return;

      setState(() {
        _isBookmarked = result;
      });
    } catch (e) {
      debugPrint('Bookmark checking error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Database Error: $e')));
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleBookmark() async {
    try {
      if (_isBookmarked) {
        await _service.removeBookmark(food.name);

        if (!mounted) return;

        setState(() {
          _isBookmarked = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bookmark removed successfully')),
        );
      } else {
        await _service.addBookmark(food);

        if (!mounted) return;

        setState(() {
          _isBookmarked = true;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Food bookmarked successfully')),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Food Details')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.restaurant, size: 100, color: Colors.orange),
            const SizedBox(height: 20),

            Text(
              food.name,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 12),

            Text(
              'Price: ₹${food.price.toStringAsFixed(0)}',
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 12),

            Text(food.description, style: const TextStyle(fontSize: 16)),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _toggleBookmark,
                icon: Icon(
                  _isBookmarked ? Icons.bookmark_remove : Icons.bookmark_add,
                ),
                label: Text(
                  _isLoading
                      ? 'Please wait...'
                      : _isBookmarked
                      ? 'Remove Bookmark'
                      : 'Bookmark',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
