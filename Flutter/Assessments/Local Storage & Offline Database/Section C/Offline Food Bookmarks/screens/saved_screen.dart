import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/models/food_item.dart';
import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/services/bookmark_service.dart';
import 'package:flutter/material.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  final BookmarkService _service = BookmarkService();

  List<FoodItem> _savedFoods = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    BookmarkService.bookmarksChanged.addListener(_loadBookmarks);

    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final foods = await _service.getBookmarks();

      if (!mounted) return;

      setState(() {
        _savedFoods = foods;
      });
    } catch (e) {
      debugPrint('Error loading bookmarks: $e');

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

  Future<void> _deleteBookmark(String name) async {
    await _service.removeBookmark(name);

    // The ValueNotifier also triggers _loadBookmarks().
    // This gives the Saved screen an immediate refresh.
  }

  @override
  void dispose() {
    BookmarkService.bookmarksChanged.removeListener(_loadBookmarks);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_savedFoods.isEmpty) {
      return const Center(
        child: Text(
          'No bookmarks saved yet',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _savedFoods.length,
      itemBuilder: (context, index) {
        final food = _savedFoods[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.fastfood)),
            title: Text(
              food.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              '₹${food.price.toStringAsFixed(0)}\n${food.description}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            isThreeLine: true,
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                _deleteBookmark(food.name);
              },
            ),
          ),
        );
      },
    );
  }
}
