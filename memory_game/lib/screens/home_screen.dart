import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lottie/lottie.dart';
import '../services/game_service.dart';
import '../services/audio_service.dart';
import 'game_screen.dart';
import 'settings_screen.dart';
import 'leaderboard_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final gameService = Provider.of<GameService>(context);
    final currentTheme = gameService.currentTheme;
    final size = MediaQuery.of(context).size;
    
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              currentTheme.primaryColor,
              currentTheme.secondaryColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 40),
              
              // Game Logo/Title
              _buildGameTitle(),
              
              const SizedBox(height: 40),
              
              // Animation
              Expanded(
                flex: 2,
                child: Lottie.asset(
                  'assets/images/memory_cards.json',
                  width: size.width * 0.6,
                  repeat: true,
                  animate: true,
                  // Provide a placeholder if the asset is not available
                  errorBuilder: (context, error, stackTrace) {
                    return Image.asset(
                      'assets/images/placeholder.png',
                      width: size.width * 0.6,
                    );
                  },
                ),
              ),
              
              // Player info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: _buildPlayerInfo(context, gameService),
              ),
              
              const SizedBox(height: 20),
              
              // Game Buttons
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildPlayButton(context, gameService),
                      const SizedBox(height: 16),
                      _buildSettingsButton(context),
                      const SizedBox(height: 16),
                      _buildLeaderboardButton(context),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildGameTitle() {
    return const Text(
      'Игра с карти',
      style: TextStyle(
        fontSize: 40,
        fontWeight: FontWeight.bold,
        color: Colors.white,
        shadows: [
          Shadow(
            color: Colors.black26,
            offset: Offset(2, 2),
            blurRadius: 4,
          ),
        ],
      ),
    );
  }
  
  Widget _buildPlayerInfo(BuildContext context, GameService gameService) {
    final currentPlayer = gameService.players.isEmpty 
        ? null 
        : gameService.players[gameService.currentPlayerIndex];
    
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Играч:',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (currentPlayer != null)
                  Text(
                    currentPlayer.name,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            if (currentPlayer != null && currentPlayer.totalGames > 0) ...[
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Най-добро време:',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    '${currentPlayer.bestTime} сек.',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Общо игри:',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                  Text(
                    '${currentPlayer.totalGames}',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildPlayButton(BuildContext context, GameService gameService) {
    return ElevatedButton(
      onPressed: () {
        final audioService = AudioService();
        audioService.playSound(SoundType.click);
        
        // Navigate to game screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const GameScreen(),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        foregroundColor: Colors.white,
        minimumSize: const Size(double.infinity, 56),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.play_arrow, size: 28),
          SizedBox(width: 8),
          Text(
            'ИГРАЙ',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSettingsButton(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        final audioService = AudioService();
        audioService.playSound(SoundType.click);
        
        // Navigate to settings screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const SettingsScreen(),
          ),
        );
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white),
        minimumSize: const Size(double.infinity, 56),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.settings, size: 24),
          SizedBox(width: 8),
          Text(
            'НАСТРОЙКИ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLeaderboardButton(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        final audioService = AudioService();
        audioService.playSound(SoundType.click);
        
        // Navigate to leaderboard screen
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const LeaderboardScreen(),
          ),
        );
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: Colors.white),
        minimumSize: const Size(double.infinity, 56),
      ),
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.emoji_events, size: 24),
          SizedBox(width: 8),
          Text(
            'РЕЗУЛТАТИ',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
} 