import 'package:flutter/material.dart';

class CardItem {
  final int id;
  final String value;
  final String category;
  final Color color;
  bool isFlipped;
  bool isMatched;
  double rotationY;
  double scale;
  Offset position;
  
  CardItem({
    required this.id,
    required this.value,
    this.category = 'general',
    this.color = Colors.blue,
    this.isFlipped = false,
    this.isMatched = false,
    this.rotationY = 0,
    this.scale = 1.0,
    this.position = Offset.zero,
  });
  
  CardItem copyWith({
    int? id,
    String? value,
    String? category,
    Color? color,
    bool? isFlipped,
    bool? isMatched,
    double? rotationY,
    double? scale,
    Offset? position,
  }) {
    return CardItem(
      id: id ?? this.id,
      value: value ?? this.value,
      category: category ?? this.category, 
      color: color ?? this.color,
      isFlipped: isFlipped ?? this.isFlipped,
      isMatched: isMatched ?? this.isMatched,
      rotationY: rotationY ?? this.rotationY,
      scale: scale ?? this.scale,
      position: position ?? this.position,
    );
  }
} 