import 'package:flutter/material.dart';

class ItemNavEntity {
  final String id;
  final String title;
  final String route;
  final IconData? icon;

  ItemNavEntity({
    required this.id,
    required this.title,
    required this.route,
    this.icon,
  });
}