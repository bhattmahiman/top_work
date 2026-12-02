import 'package:flutter/material.dart';

class DetailScreen extends StatefulWidget {
  final Map<String, dynamic> arguments;
  const DetailScreen({super.key, required this.arguments});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Restaurant Details"),
        backgroundColor: Colors.deepOrange,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.restaurant_menu, size: 60, color: Colors.deepOrange),
            Text(
              "${widget.arguments["name"]}",
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            ),
            Text(
              "Cuisine : ${widget.arguments["cuisine"]}",
              style: TextStyle(fontSize: 26),
            ),
            Text(
              "Ratings : ${widget.arguments["rating"]} ⭐",
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}
