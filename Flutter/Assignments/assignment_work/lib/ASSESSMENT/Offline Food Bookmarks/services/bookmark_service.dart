import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/database/database_helper.dart';
import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/models/food_item.dart';
import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

class BookmarkService {
  static final ValueNotifier<int> bookmarksChanged = ValueNotifier(0);

  // Add Bookmark
  Future<int> addBookmark(FoodItem foodItem) async {
    final db = await DatabaseHelper.database;

    final result = await db.insert(
      'bookmarks',
      foodItem.toMap(),
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );

    if (result != -1) {
      bookmarksChanged.value++;
    }

    return result;
  }

  // Get All Bookmarks
  Future<List<FoodItem>> getBookmarks() async {
    final db = await DatabaseHelper.database;

    final List<Map<String, dynamic>> maps = await db.query('bookmarks');

    return maps.map((map) => FoodItem.fromMap(map)).toList();
  }

  // Remove Bookmark
  Future<int> removeBookmark(String name) async {
    final db = await DatabaseHelper.database;

    final result = await db.delete(
      'bookmarks',
      where: 'name = ?',
      whereArgs: [name],
    );

    if (result > 0) {
      bookmarksChanged.value++;
    }

    return result;
  }

  // Check Bookmark
  Future<bool> isBookmarked(String name) async {
    final db = await DatabaseHelper.database;

    final result = await db.query(
      'bookmarks',
      where: 'name = ?',
      whereArgs: [name],
    );

    return result.isNotEmpty;
  }
}
