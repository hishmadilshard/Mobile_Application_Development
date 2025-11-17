import 'package:flutter/material.dart';

class CustomIcons {
  static const IconData health = Icons.health_and_safety;
  static const IconData dashboard = Icons.dashboard;
  static const IconData records = Icons.list_alt;
  static const IconData profile = Icons.person;
  static const IconData add = Icons.add;
  static const IconData water = Icons.water_drop;
  static const IconData steps = Icons.directions_walk;
  static const IconData calories = Icons.local_fire_department;
  static const IconData calendar = Icons.calendar_today;
  static const IconData search = Icons.search;
  static const IconData clear = Icons.clear;
  static const IconData fitness = Icons.settings_accessibility;
  static const IconData insights = Icons.insights;
  static const IconData history = Icons.history;
  static const IconData track = Icons.track_changes;
}

class CustomIcon extends StatelessWidget {
  final IconData icon;
  final Color? color;
  final double? size;

  const CustomIcon({
    super.key,
    required this.icon,
    this.color,
    this.size,
  });

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      color: color,
      size: size,
    );
  }
}