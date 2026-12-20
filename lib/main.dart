import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const GoBelApp());
}

const Color gobelGreen = Color(0xFF087F5B);
const Color gobelDark = Color(0xFF064E3B);
const Color gobelOrange = Color(0xFFFF8A00);

class Food {
  String id;
  String name;
  String category;
  String hotel;
  String image;
  String description;
  double price;
  double rating;
  bool available;
  bool isVeg;

  Food({
    required this.id,
    required this.name,
    required this.category,
    required this.hotel,
    required this.image,
    required this.price,
    this.description = '',
    this.rating = 4.2,
    this.available = true,
    this.isVeg = true,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'hotel': hotel,
    'image': image,
    'description': description,
    'price': price,
    'rating': rating,
    'available': available,
    'isVeg': isVeg,
  };

  factory Food.fromJson(Map<String, dynamic> j) => Food(
    id: j['id'] ?? '',
    name: j['name'] ?? '',
    category: j['category'] ?? 'All',
    hotel: j['hotel'] ?? '',
    image: j['image'] ?? '',
    description: j['description'] ?? '',
    price: (j['price'] as num?)?.toDouble() ?? 0,
    rating: (j['rating'] as num?)?.toDouble() ?? 4.2,
    available: j['available'] ?? true,
    isVeg: j['isVeg'] ?? true,
  );
}

class GoBelApp extends StatefulWidget {
  const GoBelApp({super.key});

  @override
  State<GoBelApp> createState() => _GoBelAppState();
}

class _GoBelAppState extends State<GoBelApp> {
  bool darkMode = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GoBel Food',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gobelGreen,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F7),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: gobelGreen,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: darkMode ? ThemeMode.dark : ThemeMode.light,
      home: FoodHome(
        darkMode: darkMode,
        onThemeChanged: (v) {
          setState(() => darkMode = v);
        },
      ),
    );
  }
}
