import 'package:flutter/material.dart';

class GameInfoPanel extends StatelessWidget {
  final int attempts;
  final int score;
  final int secondsElapsed;
  final bool timerEnabled;
  final int secondsRemaining;
  
  const GameInfoPanel({
    Key? key,
    required this.attempts,
    required this.score,
    required this.secondsElapsed,
    required this.timerEnabled,
    required this.secondsRemaining,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16.0),
          topRight: Radius.circular(16.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            offset: const Offset(0, -3),
            blurRadius: 6.0,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildInfoItem(
            context,
            'Опити',
            '$attempts',
            Icons.touch_app,
          ),
          _buildInfoItem(
            context,
            'Двойки',
            '$score',
            Icons.emoji_events,
          ),
          _buildInfoItem(
            context,
            timerEnabled ? 'Оставащо' : 'Време',
            _formatTime(timerEnabled ? secondsRemaining : secondsElapsed),
            timerEnabled ? Icons.hourglass_bottom : Icons.timer,
            highPriority: timerEnabled && secondsRemaining <= 30,
          ),
        ],
      ),
    );
  }
  
  Widget _buildInfoItem(
    BuildContext context,
    String label,
    String value,
    IconData icon, {
    bool highPriority = false,
  }) {
    final color = highPriority ? Colors.red : Theme.of(context).primaryColor;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(icon, color: color, size: 20),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: highPriority ? Colors.red : Colors.black87,
          ),
        ),
      ],
    );
  }
  
  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
} 