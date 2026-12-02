import 'package:assignment_work/ASSESSMENT/task_1/detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:assignment_work/ASSESSMENT/task_1/models/restaurant.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Restaurant> restaurants = [
    Restaurant(name: "Pizza Palace", cuisine: "Italian", rating: 4.5),
    Restaurant(name: "Burger House", cuisine: "Fast Food", rating: 4.2),
    Restaurant(name: "Spice Garden", cuisine: "Indian", rating: 4.8),
  ];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Restaurant App"),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: ListView.builder(
        itemCount: restaurants.length,
        itemBuilder: (context, index) {
          final restaurant = restaurants[index];

          return Padding(
            padding: const EdgeInsets.all(10.0),
            child: Card(
              child: ListTile(
                leading: Icon(Icons.restaurant, color: Colors.deepOrange),
                title: Text(restaurant.name),
                subtitle: Text(
                  "${restaurant.cuisine} • Rating : ${restaurant.rating}",
                ),
                trailing: Icon(Icons.arrow_forward_ios),
                tileColor: const Color.fromARGB(255, 240, 197, 184),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => DetailScreen(
                        arguments: {
                          'name': restaurant.name,
                          'cuisine': restaurant.cuisine,
                          'rating': restaurant.rating,
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
