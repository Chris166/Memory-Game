import 'package:flutter/material.dart';
import '../models/player.dart';

class PlayerTurnIndicator extends StatelessWidget {
  final List<Player> players;
  final int currentPlayerIndex;
  
  const PlayerTurnIndicator({
    Key? key,
    required this.players,
    required this.currentPlayerIndex,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 60,
      margin: const EdgeInsets.only(bottom: 16),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: players.length,
        itemBuilder: (context, index) {
          final isCurrentPlayer = index == currentPlayerIndex;
          
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isCurrentPlayer
                  ? Theme.of(context).primaryColor.withOpacity(0.9)
                  : Colors.grey.withOpacity(0.5),
              borderRadius: BorderRadius.circular(30),
              border: isCurrentPlayer
                  ? Border.all(color: Colors.white, width: 2)
                  : null,
              boxShadow: isCurrentPlayer
                  ? [
                      BoxShadow(
                        color: Theme.of(context).primaryColor.withOpacity(0.5),
                        blurRadius: 10,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  backgroundColor: isCurrentPlayer
                      ? Colors.white
                      : Theme.of(context).primaryColor.withOpacity(0.7),
                  radius: 15,
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isCurrentPlayer
                          ? Theme.of(context).primaryColor
                          : Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  players[index].name,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: isCurrentPlayer
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: isCurrentPlayer ? 16 : 14,
                  ),
                ),
                if (isCurrentPlayer) ...[
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 20,
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
} 