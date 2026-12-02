import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/screens/browse_screen.dart';
import 'package:assignment_work/ASSESSMENT/Offline%20Food%20Bookmarks/screens/saved_screen.dart';
import 'package:flutter/material.dart';

class HomeScreenFood extends StatefulWidget {
  const HomeScreenFood({super.key});

  @override
  State<HomeScreenFood> createState() => _HomeScreenFoodState();
}

class _HomeScreenFoodState extends State<HomeScreenFood> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [BrowseScreen(), SavedScreen()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Browse Food' : 'Saved Bookmarks'),
        centerTitle: true,
      ),

      body: IndexedStack(index: _selectedIndex, children: _screens),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu),
            label: 'Browse',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.bookmark), label: 'Saved'),
        ],
      ),
    );
  }
}
