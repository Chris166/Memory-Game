import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:confetti/confetti.dart';
import 'dart:math';
import '../services/game_service.dart';
import '../widgets/memory_card.dart';
import '../widgets/game_info_panel.dart';
import '../widgets/game_timer.dart';
import '../widgets/player_turn_indicator.dart';
import '../models/game_settings.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({Key? key}) : super(key: key);

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> with WidgetsBindingObserver {
  late ConfettiController _confettiController;
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _confettiController = ConfettiController(duration: const Duration(seconds: 5));
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final gameService = Provider.of<GameService>(context, listen: false);
      gameService.resetGame();
      gameService.startGame();
    });
  }
  
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _confettiController.dispose();
    super.dispose();
  }
  
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final gameService = Provider.of<GameService>(context, listen: false);
    if (state == AppLifecycleState.paused) {
      gameService.pauseGame();
    } else if (state == AppLifecycleState.resumed) {
      // Don't auto-resume if the game is over or was manually paused
      if (!gameService.isGameOver && !gameService.isGamePaused) {
        gameService.resumeGame();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final gameService = Provider.of<GameService>(context);
    final currentTheme = gameService.currentTheme;
    final settings = gameService.settings;
    
    // Show confetti when game is won
    if (gameService.isGameWon) {
      _confettiController.play();
    }
    
    return WillPopScope(
      onWillPop: () async {
        gameService.pauseGame();
        final result = await _showExitConfirmationDialog(context);
        if (result == true) {
          return true;
        } else {
          if (!gameService.isGameOver) {
            gameService.resumeGame();
          }
          return false;
        }
      },
      child: Scaffold(
        body: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                currentTheme.primaryColor.withOpacity(0.8),
                currentTheme.secondaryColor.withOpacity(0.8),
              ],
            ),
          ),
          child: SafeArea(
            child: Stack(
              children: [
                // Game content
                Column(
                  children: [
                    _buildHeader(context, gameService),
                    
                    if (settings.multiplayerEnabled && settings.numberOfPlayers > 1)
                      PlayerTurnIndicator(
                        players: gameService.players,
                        currentPlayerIndex: gameService.currentPlayerIndex,
                      ),
                    
                    Expanded(
                      child: _buildGameBoard(context, gameService),
                    ),
                    
                    GameInfoPanel(
                      attempts: gameService.attempts,
                      score: gameService.score,
                      secondsElapsed: gameService.secondsElapsed,
                      timerEnabled: settings.timerEnabled,
                      secondsRemaining: gameService.secondsRemaining,
                    ),
                  ],
                ),
                
                // Pause overlay
                if (gameService.isGamePaused && !gameService.isGameOver)
                  _buildPauseOverlay(context, gameService),
                
                // Game over overlay
                if (gameService.isGameOver)
                  _buildGameOverOverlay(context, gameService),
                
                // Confetti effect
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confettiController,
                    blastDirection: pi / 2, // straight up
                    maxBlastForce: 20,
                    minBlastForce: 10,
                    emissionFrequency: 0.05,
                    numberOfParticles: 50,
                    gravity: 0.2,
                    colors: const [
                      Colors.green,
                      Colors.blue,
                      Colors.pink,
                      Colors.orange,
                      Colors.purple,
                      Colors.yellow,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        floatingActionButton: _buildControlButton(context, gameService),
      ),
    );
  }
  
  Widget _buildHeader(BuildContext context, GameService gameService) {
    final settings = gameService.settings;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () {
              gameService.pauseGame();
              Navigator.of(context).pop();
            },
          ),
          
          if (settings.timerEnabled)
            GameTimer(
              seconds: gameService.secondsRemaining,
              isCountdown: true,
            ),
          
          if (!settings.timerEnabled)
            GameTimer(
              seconds: gameService.secondsElapsed,
              isCountdown: false,
            ),
          
          IconButton(
            icon: Icon(
              gameService.isGamePaused 
                  ? Icons.play_arrow 
                  : Icons.pause,
              color: Colors.white,
            ),
            onPressed: () {
              if (gameService.isGamePaused) {
                gameService.resumeGame();
              } else {
                gameService.pauseGame();
              }
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildGameBoard(BuildContext context, GameService gameService) {
    final columns = gameService.settings.difficulty.columns;
    
    if (gameService.cards.isEmpty) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: GridView.builder(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: 8.0,
          mainAxisSpacing: 8.0,
          childAspectRatio: 0.7,
        ),
        itemCount: gameService.cards.length,
        itemBuilder: (context, index) {
          return MemoryCard(
            card: gameService.cards[index],
            onCardPressed: () => gameService.onCardPressed(gameService.cards[index]),
            animationsEnabled: gameService.settings.animationsEnabled,
          );
        },
      ),
    );
  }
  
  Widget _buildPauseOverlay(BuildContext context, GameService gameService) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'ПАУЗА',
              style: TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                gameService.resumeGame();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'ПРОДЪЛЖИ',
                style: TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: () {
                gameService.resetGame();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: const BorderSide(color: Colors.white),
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'РЕСТАРТИРАЙ',
                style: TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'ИЗХОД',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildGameOverOverlay(BuildContext context, GameService gameService) {
    return Container(
      color: Colors.black87,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              gameService.isGameWon ? 'ПОЗДРАВЛЕНИЯ!' : 'КРАЙ НА ИГРАТА',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              gameService.isGameWon
                  ? 'Успяхте да намерите всички двойки!'
                  : 'Времето изтече!',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 30),
            _buildGameStats(context, gameService),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                gameService.resetGame();
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 16,
                ),
              ),
              child: const Text(
                'ИГРАЙ ОТНОВО',
                style: TextStyle(fontSize: 18),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
                'НАЗАД КЪМ МЕНЮ',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildGameStats(BuildContext context, GameService gameService) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 40),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _buildStatRow('Време:', '${gameService.finalTime} секунди'),
          const SizedBox(height: 8),
          _buildStatRow('Опити:', '${gameService.attempts}'),
          const SizedBox(height: 8),
          _buildStatRow('Намерени двойки:', '${gameService.score}'),
          const SizedBox(height: 8),
          _buildStatRow('Трудност:', gameService.settings.difficulty.name),
        ],
      ),
    );
  }
  
  Widget _buildStatRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
  
  Widget _buildControlButton(BuildContext context, GameService gameService) {
    if (gameService.isGameOver) {
      return FloatingActionButton(
        onPressed: () {
          gameService.resetGame();
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.refresh),
      );
    }
    
    if (gameService.isGamePaused) {
      return FloatingActionButton(
        onPressed: () {
          gameService.resumeGame();
        },
        backgroundColor: Colors.green,
        child: const Icon(Icons.play_arrow),
      );
    }
    
    return FloatingActionButton(
      onPressed: () {
        gameService.pauseGame();
      },
      backgroundColor: Colors.orange,
      child: const Icon(Icons.pause),
    );
  }
  
  Future<bool?> _showExitConfirmationDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: const Text('Напускане на играта'),
          content: const Text(
            'Сигурни ли сте, че искате да прекратите текущата игра?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('НЕ'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('ДА'),
            ),
          ],
        );
      },
    );
  }
} 