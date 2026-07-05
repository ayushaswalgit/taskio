import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class GoalEntity extends Equatable {
  const GoalEntity({
    required this.id,
    required this.title,
    this.description = '',
    this.isCompleted = false,
    this.color
  });

  final int  id;
  final String title;
  final String description;
  final String ?color;
  final bool isCompleted;


  @override
  List<Object?> get props => [id, title, description, isCompleted,color];
}
class GoalColorHelper {
  static Color fromString(String? color) {
    switch (color?.toLowerCase()) {
      case 'green':
        return Colors.green;

      case 'orange':
        return Colors.orange;

      case 'red':
        return Colors.red;

      case 'purple':
        return Colors.purple;

      case 'blue':
      default:
        return Colors.blue;
    }
  }
}