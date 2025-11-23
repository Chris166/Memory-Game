import 'package:flutter/material.dart';

class GameTheme {
  final String name;
  final Color primaryColor;
  final Color secondaryColor;
  final Color cardBackColor;
  final Color backgroundColor;
  final String backgroundImage;
  final List<String> cardValues;
  final String category;
  
  GameTheme({
    required this.name,
    required this.primaryColor,
    required this.secondaryColor,
    required this.cardBackColor,
    required this.backgroundColor,
    required this.backgroundImage,
    required this.cardValues,
    required this.category,
  });
  
  static List<GameTheme> availableThemes = [
    GameTheme(
      name: 'Емотикони',
      primaryColor: Colors.blue,
      secondaryColor: Colors.lightBlue,
      cardBackColor: Colors.blueAccent,
      backgroundColor: Colors.white,
      backgroundImage: '',
      category: 'emoji',
      cardValues: [
        '🍎', '🍌', '🍒', '🍇', '🍉', '🍍', '🥝', '🥥',
        '🍓', '🍐', '🥭', '🍑', '🍊', '🍋', '🥑', '🥦',
      ],
    ),
    GameTheme(
      name: 'Животни',
      primaryColor: Colors.green,
      secondaryColor: Colors.lightGreen,
      cardBackColor: Colors.greenAccent,
      backgroundColor: Colors.white,
      backgroundImage: '',
      category: 'animals',
      cardValues: [
        '🐶', '🐱', '🐭', '🐹', '🐰', '🦊', '🐻', '🐼',
        '🐨', '🐯', '🦁', '🐮', '🐷', '🐸', '🐵', '🐔',
      ],
    ),
    GameTheme(
      name: 'Спорт',
      primaryColor: Colors.orange,
      secondaryColor: Colors.amber,
      cardBackColor: Colors.orangeAccent,
      backgroundColor: Colors.white,
      backgroundImage: '',
      category: 'sports',
      cardValues: [
        '⚽', '🏀', '🏈', '⚾', '🎾', '🏐', '🏉', '🎱',
        '🏓', '🏸', '🥊', '🥋', '⛳', '🏹', '🎣', '🥌',
      ],
    ),
    GameTheme(
      name: 'Транспорт',
      primaryColor: Colors.red,
      secondaryColor: Colors.redAccent,
      cardBackColor: Colors.red.shade300,
      backgroundColor: Colors.white,
      backgroundImage: '',
      category: 'transport',
      cardValues: [
        '🚗', '🚕', '🚙', '🚌', '🚎', '🏎️', '🚓', '🚑',
        '🚒', '🚐', '🚚', '🚛', '🚜', '🛴', '🚲', '🛵',
      ],
    ),
  ];
} 