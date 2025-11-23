class GameSettings {
  final GameDifficulty difficulty;
  final bool soundEnabled;
  final bool musicEnabled;
  final bool vibrationEnabled;
  final bool animationsEnabled;
  final String themeKey;
  final bool timerEnabled;
  final int timerSeconds;
  final bool multiplayerEnabled;
  final int numberOfPlayers;
  
  GameSettings({
    this.difficulty = GameDifficulty.medium,
    this.soundEnabled = true,
    this.musicEnabled = true,
    this.vibrationEnabled = true,
    this.animationsEnabled = true,
    this.themeKey = 'Емотикони',
    this.timerEnabled = false,
    this.timerSeconds = 60,
    this.multiplayerEnabled = false,
    this.numberOfPlayers = 2,
  });
  
  GameSettings copyWith({
    GameDifficulty? difficulty,
    bool? soundEnabled,
    bool? musicEnabled,
    bool? vibrationEnabled,
    bool? animationsEnabled,
    String? themeKey,
    bool? timerEnabled,
    int? timerSeconds,
    bool? multiplayerEnabled,
    int? numberOfPlayers,
  }) {
    return GameSettings(
      difficulty: difficulty ?? this.difficulty,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      musicEnabled: musicEnabled ?? this.musicEnabled,
      vibrationEnabled: vibrationEnabled ?? this.vibrationEnabled,
      animationsEnabled: animationsEnabled ?? this.animationsEnabled,
      themeKey: themeKey ?? this.themeKey,
      timerEnabled: timerEnabled ?? this.timerEnabled,
      timerSeconds: timerSeconds ?? this.timerSeconds,
      multiplayerEnabled: multiplayerEnabled ?? this.multiplayerEnabled,
      numberOfPlayers: numberOfPlayers ?? this.numberOfPlayers,
    );
  }
  
  Map<String, dynamic> toJson() {
    return {
      'difficulty': difficulty.toString(),
      'soundEnabled': soundEnabled,
      'musicEnabled': musicEnabled,
      'vibrationEnabled': vibrationEnabled,
      'animationsEnabled': animationsEnabled,
      'themeKey': themeKey,
      'timerEnabled': timerEnabled,
      'timerSeconds': timerSeconds,
      'multiplayerEnabled': multiplayerEnabled,
      'numberOfPlayers': numberOfPlayers,
    };
  }
  
  factory GameSettings.fromJson(Map<String, dynamic> json) {
    return GameSettings(
      difficulty: _difficultyFromString(json['difficulty'] as String? ?? 'GameDifficulty.medium'),
      soundEnabled: json['soundEnabled'] as bool? ?? true,
      musicEnabled: json['musicEnabled'] as bool? ?? true,
      vibrationEnabled: json['vibrationEnabled'] as bool? ?? true,
      animationsEnabled: json['animationsEnabled'] as bool? ?? true,
      themeKey: json['themeKey'] as String? ?? 'Емотикони',
      timerEnabled: json['timerEnabled'] as bool? ?? false,
      timerSeconds: json['timerSeconds'] as int? ?? 60,
      multiplayerEnabled: json['multiplayerEnabled'] as bool? ?? false,
      numberOfPlayers: json['numberOfPlayers'] as int? ?? 2,
    );
  }
  
  static GameDifficulty _difficultyFromString(String value) {
    switch (value) {
      case 'GameDifficulty.easy':
        return GameDifficulty.easy;
      case 'GameDifficulty.medium':
        return GameDifficulty.medium;
      case 'GameDifficulty.hard':
        return GameDifficulty.hard;
      case 'GameDifficulty.expert':
        return GameDifficulty.expert;
      default:
        return GameDifficulty.medium;
    }
  }
}

enum GameDifficulty {
  easy,
  medium,
  hard,
  expert,
}

extension GameDifficultyExtension on GameDifficulty {
  String get name {
    switch (this) {
      case GameDifficulty.easy:
        return 'Лесно';
      case GameDifficulty.medium:
        return 'Средно';
      case GameDifficulty.hard:
        return 'Трудно';
      case GameDifficulty.expert:
        return 'Експерт';
    }
  }
  
  int get gridSize {
    switch (this) {
      case GameDifficulty.easy:
        return 8; // 4x2 grid
      case GameDifficulty.medium:
        return 16; // 4x4 grid
      case GameDifficulty.hard:
        return 24; // 6x4 grid
      case GameDifficulty.expert:
        return 36; // 6x6 grid
    }
  }
  
  int get columns {
    switch (this) {
      case GameDifficulty.easy:
        return 4;
      case GameDifficulty.medium:
        return 4;
      case GameDifficulty.hard:
        return 6;
      case GameDifficulty.expert:
        return 6;
    }
  }
  
  int get rows {
    switch (this) {
      case GameDifficulty.easy:
        return 2;
      case GameDifficulty.medium:
        return 4;
      case GameDifficulty.hard:
        return 4;
      case GameDifficulty.expert:
        return 6;
    }
  }
  
  int get timeLimit {
    switch (this) {
      case GameDifficulty.easy:
        return 60; // 1 minute
      case GameDifficulty.medium:
        return 120; // 2 minutes
      case GameDifficulty.hard:
        return 180; // 3 minutes
      case GameDifficulty.expert:
        return 240; // 4 minutes
    }
  }
}