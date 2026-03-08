import 'package:flutter/material.dart';

/// CategoryModel represents a category item with an icon and a label.
/// It is used for displaying filter chips or category-based navigation.
class CategoryModel {
  // The icon representing the category.
  final IconData icon;
  
  // The display name of the category.
  final String label;

  const CategoryModel({required this.icon, required this.label});

  /// A static list of default categories used across the app.
  static List<CategoryModel> get defaults => const [
    CategoryModel(icon: Icons.auto_awesome_rounded, label: 'For You'),
    CategoryModel(icon: Icons.home_rounded, label: 'Home'),
    CategoryModel(icon: Icons.restaurant_rounded, label: 'Food'),
    CategoryModel(icon: Icons.checkroom_rounded, label: 'Fashion'),
    CategoryModel(icon: Icons.flight_rounded, label: 'Travel'),
    CategoryModel(icon: Icons.build_rounded, label: 'DIY'),
    CategoryModel(icon: Icons.palette_rounded, label: 'Aesthetic'),
  ];
}
