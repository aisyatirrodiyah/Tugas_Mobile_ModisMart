import 'package:flutter/material.dart';
import '../models/models.dart';

/// Displays local asset product photography or network image on a clean
/// studio white background (Shopee Mall style), with gradient+icon fallback.
Widget buildProductVisual(
  Product prod, {
  double iconSize = 54,
  BoxFit fit = BoxFit.contain,
}) {
  return buildImageByPath(
    prod.imagePath,
    gradientColors: prod.gradientColors,
    fallbackIcon: prod.icon,
    iconSize: iconSize,
    fit: fit,
  );
}

Widget buildImageByPath(
  String path, {
  List<Color> gradientColors = const [Color(0xFFEE4D2D), Color(0xFFFF7337)],
  IconData fallbackIcon = Icons.shopping_bag_rounded,
  double iconSize = 54,
  BoxFit fit = BoxFit.contain,
}) {
  Widget fallback() => Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
        ),
        child: Center(
          child: Icon(fallbackIcon, size: iconSize, color: Colors.white),
        ),
      );

  if (path.isEmpty) return fallback();

  final isNetwork = path.startsWith('http://') || path.startsWith('https://');
  return Container(
    color: Colors.white,
    padding: const EdgeInsets.all(6),
    child: isNetwork
        ? Image.network(
            path,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => fallback(),
          )
        : Image.asset(
            path,
            fit: fit,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (_, __, ___) => fallback(),
          ),
  );
}
