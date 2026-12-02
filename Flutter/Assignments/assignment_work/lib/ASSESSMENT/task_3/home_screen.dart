import 'package:assignment_work/ASSESSMENT/task_3/models/restaurant.dart';
import 'package:flutter/material.dart';

class HomeScreenTask3 extends StatefulWidget {
  const HomeScreenTask3({super.key});

  @override
  State<HomeScreenTask3> createState() => _HomeScreenTask3State();
}

class _HomeScreenTask3State extends State<HomeScreenTask3> {
  int selectedIndex = 0;

  List<Restaurant> restaurants = [
    Restaurant(name: "Pizza Palace", cuisine: "Italian"),
    Restaurant(name: "Burger House", cuisine: "Fast Food"),
    Restaurant(name: "Spice Garden", cuisine: "Indian"),
    Restaurant(name: "Dragon Kitchen", cuisine: "Chinese"),
    Restaurant(name: "Green Leaf", cuisine: "Pure Veg"),
  ];

  List<Restaurant> favourites = [];

  void addToFavourites(Restaurant restaurant) {
    if (!favourites.contains(restaurant)) {
      favourites.add(restaurant);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("${restaurant.name} added to favourites")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(selectedIndex == 0 ? "Restaurants" : "Favourites"),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),

      body: selectedIndex == 0
          ? ListView.builder(
              itemCount: restaurants.length,
              itemBuilder: (context, index) {
                final restaurant = restaurants[index];
                return GestureDetector(
                  child: Card(
                    child: ListTile(
                      title: Text("${restaurant.name}"),
                      leading: Icon(Icons.restaurant),
                      subtitle: Text("${restaurant.cuisine}"),
                      trailing: IconButton(
                        onPressed: () {
                          setState(() {
                            if (!favourites.contains(restaurant)) {
                              favourites.add(restaurant);
                            } else {
                              favourites.remove(restaurant);
                            }
                          });
                        },
                        icon: Icon(
                          favourites.contains(restaurant)
                              ? Icons.favorite
                              : Icons.favorite_border,
                        ),
                        color: Colors.red,
                      ),
                    ),
                  ),
                );
              },
            )
          : favourites.isEmpty
          ? Center(child: Text("No Favourite item"))
          : ListView.builder(
              itemCount: favourites.length,
              itemBuilder: (context, index) {
                final restaurant = favourites[index];

                return Card(
                  child: ListTile(
                    title: Text("${restaurant.name}"),
                    leading: Icon(Icons.restaurant),
                    subtitle: Text("${restaurant.cuisine}"),
                    trailing: Icon(Icons.favorite, color: Colors.red),
                  ),
                );
              },
            ),

      bottomNavigationBar: BottomNavigationBar(
        currentIndex: selectedIndex,
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        selectedItemColor: Colors.deepOrange,
        items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant),
            label: "Restaurants",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            label: "Favourites",
          ),
        ],
      ),
    );
  }
}
