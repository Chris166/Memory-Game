class Player {
  final String name;
  int totalGames;
  int wins;
  List<GameScore> scores;
  
  Player({
    required this.name,
    this.totalGames = 0,
    this.wins = 0,
    this.scores = const [],
  });
  
  double get averageScore {
    if (scores.isEmpty) return 0;
    double total = 0;
    for (var score in scores) {
      total += score.score;
    }
    return total / scores.length;
  }
  
  int get bestTime {
    if (scores.isEmpty) return 0;
    int best = scores[0].time;
    for (var score in scores) {
      if (score.time < best) {
        best = score.time;
      }
    }
    return best;
  }
  
  void addScore(GameScore score) {
    scores.add(score);
    totalGames++;
    if (score.isWin) wins++;
  }
  
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'totalGames': totalGames,
      'wins': wins,
      'scores': scores.map((s) => s.toJson()).toList(),
    };
  }
  
  factory Player.fromJson(Map<String, dynamic> json) {
    return Player(
      name: json['name'] as String? ?? 'Unknown',
      totalGames: json['totalGames'] as int? ?? 0,
      wins: json['wins'] as int? ?? 0,
      scores: (json['scores'] as List<dynamic>?)
              ?.map((s) => GameScore.fromJson(s as Map<String, dynamic>))
              .toList() ?? [],
    );
  }
}

class GameScore {
  final int score;
  final int time;
  final String difficulty;
  final String theme;
  final DateTime date;
  final bool isWin;
  
  GameScore({
    required this.score,
    required this.time,
    required this.difficulty,
    required this.theme,
    required this.date,
    required this.isWin,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'score': score,
      'time': time,
      'difficulty': difficulty,
      'theme': theme,
      'date': date.toIso8601String(),
      'isWin': isWin,
    };
  }
  
  factory GameScore.fromJson(Map<String, dynamic> json) {
    return GameScore(
      score: json['score'] as int? ?? 0,
      time: json['time'] as int? ?? 0,
      difficulty: json['difficulty'] as String? ?? 'Средно',
      theme: json['theme'] as String? ?? 'Емотикони',
      date: json['date'] != null 
          ? DateTime.parse(json['date'] as String) 
          : DateTime.now(),
      isWin: json['isWin'] as bool? ?? false,
    );
  }
}