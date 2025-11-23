import 'dart:async';
import 'package:flutter/material.dart';
import '../models/card_item.dart';
import '../models/game_settings.dart';
import '../models/game_theme.dart';
import '../models/player.dart';
import 'audio_service.dart';
import 'storage_service.dart';

class GameService extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  final AudioService _audioService = AudioService();
  
  List<CardItem> cards = [];
  GameSettings settings = GameSettings();
  GameTheme currentTheme = GameTheme.availableThemes[0];
  int attempts = 0;
  int score = 0;
  bool isProcessing = false;
  bool isGameOver = false;
  bool isGamePaused = false;
  bool isGameWon = false;
  CardItem? selectedCard;
  Timer? gameTimer;
  int secondsElapsed = 0;
  int secondsRemaining = 0;
  int finalTime = 0; // Preserved time for display after game ends
  List<Player> players = [];
  int currentPlayerIndex = 0;
  
  GameService() {
    _initialize();
  }
  
  Future<void> _initialize() async {
    settings = await _storageService.loadSettings();
    
    // Apply settings
    _audioService.setSoundEnabled(settings.soundEnabled);
    _audioService.setMusicEnabled(settings.musicEnabled);
    
    // Get current theme
    currentTheme = GameTheme.availableThemes.firstWhere(
      (theme) => theme.name == settings.themeKey,
      orElse: () => GameTheme.availableThemes[0],
    );
    
    // Load players
    players = await _storageService.getPlayers();
    
    if (players.isEmpty) {
      players.add(Player(name: 'Играч 1'));
      await _storageService.savePlayer(players[0]);
      await _storageService.saveCurrentPlayer(players[0].name);
    }
    
    String? currentPlayerName = await _storageService.getCurrentPlayerName();
    if (currentPlayerName != null) {
      currentPlayerIndex = players.indexWhere((p) => p.name == currentPlayerName);
      if (currentPlayerIndex < 0) currentPlayerIndex = 0;
    }
    
    // Initialize game
    initializeGame();
    notifyListeners();
  }
  
  void initializeGame() {
    // Reset game state
    attempts = 0;
    score = 0;
    isProcessing = false;
    isGameOver = false;
    isGamePaused = false;
    isGameWon = false;
    selectedCard = null;
    secondsElapsed = 0;
    finalTime = 0; // Reset final time
    
    if (settings.timerEnabled) {
      secondsRemaining = settings.timerSeconds;
    } else {
      secondsRemaining = settings.difficulty.timeLimit;
    }
    
    // Create cards based on difficulty
    int pairsNeeded = settings.difficulty.gridSize ~/ 2;
    List<String> availableValues = List.from(currentTheme.cardValues);
    availableValues.shuffle();
    availableValues = availableValues.take(pairsNeeded).toList();
    
    List<CardItem> cardsList = [];
    
    // Create pairs
    for (int i = 0; i < availableValues.length; i++) {
      cardsList.add(
        CardItem(
          id: i * 2,
          value: availableValues[i],
          category: currentTheme.category,
          color: currentTheme.cardBackColor,
        ),
      );
      cardsList.add(
        CardItem(
          id: i * 2 + 1,
          value: availableValues[i],
          category: currentTheme.category,
          color: currentTheme.cardBackColor,
        ),
      );
    }
    
    // Shuffle cards
    cardsList.shuffle();
    
    // Position cards in a grid
    int columns = settings.difficulty.columns;
    
    for (int i = 0; i < cardsList.length; i++) {
      int row = i ~/ columns;
      int col = i % columns;
      
      // Calculate offset from the grid position
      cardsList[i] = cardsList[i].copyWith(
        position: Offset(col.toDouble(), row.toDouble()),
      );
    }
    
    cards = cardsList;
    notifyListeners();
  }
  
  void startGame() {
    if (gameTimer != null) {
      gameTimer!.cancel();
    }
    
    gameTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (isGamePaused) return;
      
      // Always track elapsed time
      secondsElapsed++;
      
      // Handle countdown timer if enabled
      if (settings.timerEnabled) {
        secondsRemaining--;
        if (secondsRemaining <= 0) {
          endGame(false);
        }
      }
      
      notifyListeners();
    });
    
    _audioService.playBackgroundMusic();
  }
  
  void pauseGame() {
    isGamePaused = true;
    _audioService.pauseBackgroundMusic();
    notifyListeners();
  }
  
  void resumeGame() {
    isGamePaused = false;
    _audioService.resumeBackgroundMusic();
    notifyListeners();
  }
  
  void resetGame() {
    if (gameTimer != null) {
      gameTimer!.cancel();
      gameTimer = null;
    }
    
    initializeGame();
    startGame();
  }
  
  void endGame(bool isWin) {
    if (gameTimer != null) {
      gameTimer!.cancel();
      gameTimer = null;
    }
    
    // Save final time before any state changes
    finalTime = secondsElapsed;
    
    isGameOver = true;
    isGameWon = isWin;
    
    if (isWin) {
      _audioService.playSound(SoundType.win);
    } else {
      _audioService.playSound(SoundType.gameOver);
    }
    
    // Save game score
    _saveGameScore(isWin);
    
    notifyListeners();
  }
  
  Future<void> _saveGameScore(bool isWin) async {
    if (settings.multiplayerEnabled && players.length > 1) {
      // In multiplayer, the winner is determined by who has the highest score
      Player winner = players[0];
      int maxScore = players[0].scores.isEmpty ? 0 : players[0].scores.last.score;
      
      for (var player in players) {
        if (player.scores.isNotEmpty && player.scores.last.score > maxScore) {
          maxScore = player.scores.last.score;
          winner = player;
        }
      }
      
      // For each player, save their score
      for (var player in players) {
        bool playerWin = player == winner;
        
        await _storageService.saveCurrentPlayer(player.name);
        await _storageService.saveGameScore(
          GameScore(
            score: player.scores.isEmpty ? 0 : player.scores.last.score,
            time: finalTime,
            difficulty: settings.difficulty.name,
            theme: currentTheme.name,
            date: DateTime.now(),
            isWin: playerWin,
          ),
        );
      }
      
      // Restore the original current player
      await _storageService.saveCurrentPlayer(players[currentPlayerIndex].name);
    } else {
      // Single player - just save the score
      await _storageService.saveGameScore(
        GameScore(
          score: score,
          time: finalTime,
          difficulty: settings.difficulty.name,
          theme: currentTheme.name,
          date: DateTime.now(),
          isWin: isWin,
        ),
      );
    }
    
    // Reload players with updated scores
    players = await _storageService.getPlayers();
  }
  
  void onCardPressed(CardItem card) {
    if (isProcessing || card.isFlipped || card.isMatched || isGameOver || isGamePaused) {
      return;
    }
    
    _audioService.playSound(SoundType.flip);
    if (settings.vibrationEnabled) {
      _audioService.vibrate();
    }
    
    // Flip card
    _flipCard(card, true);
    
    if (selectedCard == null) {
      // First card flipped
      selectedCard = card;
    } else {
      // Second card flipped
      attempts++;
      isProcessing = true;
      
      // Check for match
      if (selectedCard!.value == card.value) {
        _handleMatch(selectedCard!, card);
      } else {
        _handleNoMatch(selectedCard!, card);
      }
      
      selectedCard = null;
    }
    
    notifyListeners();
  }
  
  void _flipCard(CardItem card, bool flip) {
    final index = cards.indexWhere((c) => c.id == card.id);
    if (index >= 0) {
      cards[index] = cards[index].copyWith(isFlipped: flip);
    }
  }
  
  void _handleMatch(CardItem card1, CardItem card2) {
    score++;
    
    Future.delayed(const Duration(milliseconds: 300), () {
      _audioService.playSound(SoundType.match);
      
      final index1 = cards.indexWhere((c) => c.id == card1.id);
      final index2 = cards.indexWhere((c) => c.id == card2.id);
      
      if (index1 >= 0 && index2 >= 0) {
        cards[index1] = cards[index1].copyWith(isMatched: true);
        cards[index2] = cards[index2].copyWith(isMatched: true);
      }
      
      isProcessing = false;
      
      // Check if all cards are matched
      if (cards.every((card) => card.isMatched)) {
        endGame(true);
      }
      
      // Handle multiplayer turns
      if (settings.multiplayerEnabled && players.length > 1) {
        // Current player gets a point - update their scores list
        var player = players[currentPlayerIndex];
        player.addScore(GameScore(
          score: 1,
          time: 0,
          difficulty: settings.difficulty.name,
          theme: currentTheme.name,
          date: DateTime.now(),
          isWin: false,
        ));
        
        // Player stays on their turn when they find a match
      }
      
      notifyListeners();
    });
  }
  
  void _handleNoMatch(CardItem card1, CardItem card2) {
    Future.delayed(const Duration(milliseconds: 1000), () {
      _audioService.playSound(SoundType.noMatch);
      
      _flipCard(card1, false);
      _flipCard(card2, false);
      
      isProcessing = false;
      
      // Handle multiplayer turns
      if (settings.multiplayerEnabled && players.length > 1) {
        // Switch to next player's turn
        currentPlayerIndex = (currentPlayerIndex + 1) % players.length;
      }
      
      notifyListeners();
    });
  }
  
  Future<void> updateSettings(GameSettings newSettings) async {
    settings = newSettings;
    
    // Apply new settings
    _audioService.setSoundEnabled(settings.soundEnabled);
    _audioService.setMusicEnabled(settings.musicEnabled);
    
    // Update theme
    currentTheme = GameTheme.availableThemes.firstWhere(
      (theme) => theme.name == settings.themeKey,
      orElse: () => GameTheme.availableThemes[0],
    );
    
    await _storageService.saveSettings(settings);
    
    // Reinitialize game only, don't restart the timer
    initializeGame();
    notifyListeners();
  }
  
  Future<void> addPlayer(String name) async {
    if (name.isEmpty) return;
    
    // Check if player already exists
    if (players.any((p) => p.name == name)) return;
    
    final newPlayer = Player(name: name);
    players.add(newPlayer);
    
    await _storageService.savePlayer(newPlayer);
    notifyListeners();
  }
  
  Future<void> switchPlayer(String name) async {
    final index = players.indexWhere((p) => p.name == name);
    
    if (index >= 0) {
      currentPlayerIndex = index;
      await _storageService.saveCurrentPlayer(name);
      notifyListeners();
    }
  }
  
  Future<List<Map<String, dynamic>>> getHighScores() async {
    return await _storageService.getHighScores();
  }
  
  @override
  void dispose() {
    if (gameTimer != null) {
      gameTimer!.cancel();
    }
    _audioService.dispose();
    super.dispose();
  }
}