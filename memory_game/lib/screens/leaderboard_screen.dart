import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../services/game_service.dart';
import '../models/player.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Резултати'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'ВИСОКИ РЕЗУЛТАТИ'),
            Tab(text: 'ИГРАЧИ'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHighScoresTab(),
          _buildPlayersTab(),
        ],
      ),
    );
  }
  
  Widget _buildHighScoresTab() {
    final gameService = Provider.of<GameService>(context);
    
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: gameService.getHighScores(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }
        
        if (snapshot.hasError) {
          return Center(
            child: Text('Грешка: ${snapshot.error}'),
          );
        }
        
        final highScores = snapshot.data ?? [];
        
        if (highScores.isEmpty) {
          return const Center(
            child: Text(
              'Няма записани резултати още.\nИграй, за да запишеш резултати!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          );
        }
        
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: highScores.length,
          itemBuilder: (context, index) {
            final score = highScores[index];
            final date = DateTime.parse(score['date']);
            final formattedDate = DateFormat('dd.MM.yyyy HH:mm').format(date);
            
            return Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: CircleAvatar(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                title: Text(
                  score['playerName'] ?? 'Непознат играч',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    Text('Точки: ${score['score']}'),
                    Text('Време: ${score['time']} секунди'),
                    Text('Трудност: ${score['difficulty']}'),
                    Text('Тема: ${score['theme']}'),
                    Text('Дата: $formattedDate'),
                  ],
                ),
                trailing: Icon(
                  score['isWin'] ? Icons.emoji_events : Icons.schedule,
                  color: score['isWin'] ? Colors.amber : Colors.grey,
                  size: 36,
                ),
              ),
            );
          },
        );
      },
    );
  }
  
  Widget _buildPlayersTab() {
    final gameService = Provider.of<GameService>(context);
    final players = gameService.players;
    
    if (players.isEmpty) {
      return const Center(
        child: Text(
          'Няма регистрирани играчи',
          style: TextStyle(fontSize: 16),
        ),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: players.length,
      itemBuilder: (context, index) {
        final player = players[index];
        final isCurrentPlayer = index == gameService.currentPlayerIndex;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          color: isCurrentPlayer ? Theme.of(context).primaryColor.withOpacity(0.1) : null,
          child: ExpansionTile(
            title: Row(
              children: [
                Text(
                  player.name,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isCurrentPlayer ? Theme.of(context).primaryColor : null,
                  ),
                ),
                if (isCurrentPlayer) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.star,
                    color: Colors.amber,
                    size: 20,
                  ),
                ],
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('Общо игри: ${player.totalGames}'),
                Text('Победи: ${player.wins}'),
                if (player.totalGames > 0) 
                  Text('Най-добро време: ${player.bestTime} сек.'),
              ],
            ),
            children: [
              if (player.scores.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Няма записани резултати за този играч',
                    style: TextStyle(fontStyle: FontStyle.italic),
                  ),
                )
              else
                _buildPlayerScoresList(player),
            ],
          ),
        );
      },
    );
  }
  
  Widget _buildPlayerScoresList(Player player) {
    // Sort scores by date (descending)
    final sortedScores = List.from(player.scores)
      ..sort((a, b) => b.date.compareTo(a.date));
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const Text(
            'История на резултатите',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedScores.length.clamp(0, 5), // Show only last 5 scores
            itemBuilder: (context, index) {
              final score = sortedScores[index];
              final formattedDate = DateFormat('dd.MM.yyyy HH:mm').format(score.date);
              
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  children: [
                    Icon(
                      score.isWin ? Icons.emoji_events : Icons.sports_score,
                      color: score.isWin ? Colors.amber : Colors.grey,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$formattedDate - ${score.theme} (${score.difficulty})',
                        style: TextStyle(
                          color: score.isWin ? Colors.black87 : Colors.black54,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${score.score} т. / ${score.time} сек.',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (sortedScores.length > 5) ...[
            const SizedBox(height: 8),
            const Text(
              '(показани са само последните 5 резултата)',
              style: TextStyle(
                fontStyle: FontStyle.italic,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
} 