import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/game_settings.dart';
import '../models/player.dart';

class StorageService {
  static const String _settingsKey = 'game_settings';
  static const String _playersKey = 'players';
  static const String _highScoresKey = 'high_scores';
  static const String _currentPlayerKey = 'current_player';
  
  // Singleton pattern
  static final StorageService _instance = StorageService._internal();
  
  factory StorageService() {
    return _instance;
  }
  
  StorageService._internal();
  
  Future<void> saveSettings(GameSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = jsonEncode(settings.toJson());
    await prefs.setString(_settingsKey, settingsJson);
  }
  
  Future<GameSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final settingsJson = prefs.getString(_settingsKey);
    
    if (settingsJson == null) {
      return GameSettings();
    }
    
    try {
      final Map<String, dynamic> settingsMap = jsonDecode(settingsJson);
      return GameSettings.fromJson(settingsMap);
    } catch (e) {
      return GameSettings();
    }
  }
  
  Future<void> savePlayer(Player player) async {
    final prefs = await SharedPreferences.getInstance();
    
    // Get existing players
    List<Player> players = await getPlayers();
    
    // Check if player already exists
    final index = players.indexWhere((p) => p.name == player.name);
    if (index >= 0) {
      players[index] = player;
    } else {
      players.add(player);
    }
    
    // Save updated players list
    final playersJson = jsonEncode(players.map((p) => p.toJson()).toList());
    await prefs.setString(_playersKey, playersJson);
  }
  
  Future<List<Player>> getPlayers() async {
    final prefs = await SharedPreferences.getInstance();
    final playersJson = prefs.getString(_playersKey);
    
    if (playersJson == null) {
      return [];
    }
    
    try {
      final List<dynamic> playersList = jsonDecode(playersJson);
      return playersList.map((p) => Player.fromJson(p)).toList();
    } catch (e) {
      return [];
    }
  }
  
  Future<void> saveCurrentPlayer(String playerName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentPlayerKey, playerName);
  }
  
  Future<String?> getCurrentPlayerName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_currentPlayerKey);
  }
  
  Future<Player?> getCurrentPlayer() async {
    final playerName = await getCurrentPlayerName();
    if (playerName == null) {
      return null;
    }
    
    final players = await getPlayers();
    return players.firstWhere(
      (p) => p.name == playerName,
      orElse: () => Player(name: playerName),
    );
  }
  
  Future<void> saveGameScore(GameScore score) async {
    final player = await getCurrentPlayer();
    
    if (player != null) {
      player.addScore(score);
      await savePlayer(player);
      await _updateHighScores(score);
    }
  }
  
  Future<void> _updateHighScores(GameScore newScore) async {
    final prefs = await SharedPreferences.getInstance();
    final highScoresJson = prefs.getString(_highScoresKey);
    
    List<Map<String, dynamic>> highScores = [];
    
    if (highScoresJson != null) {
      highScores = List<Map<String, dynamic>>.from(jsonDecode(highScoresJson));
    }
    
    final player = await getCurrentPlayer();
    if (player == null) return;
    
    // Add the new score with player info
    final scoreWithPlayer = {
      ...newScore.toJson(),
      'playerName': player.name,
    };
    
    highScores.add(scoreWithPlayer);
    
    // Sort by score (descending)
    highScores.sort((a, b) => b['score'].compareTo(a['score']));
    
    // Keep only the top 10 scores
    if (highScores.length > 10) {
      highScores = highScores.sublist(0, 10);
    }
    
    await prefs.setString(_highScoresKey, jsonEncode(highScores));
  }
  
  Future<List<Map<String, dynamic>>> getHighScores() async {
    final prefs = await SharedPreferences.getInstance();
    final highScoresJson = prefs.getString(_highScoresKey);
    
    if (highScoresJson == null) {
      return [];
    }
    
    try {
      return List<Map<String, dynamic>>.from(jsonDecode(highScoresJson));
    } catch (e) {
      return [];
    }
  }
  
  Future<void> clearAllData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }
} 