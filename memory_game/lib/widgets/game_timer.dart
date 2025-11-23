import 'package:flutter/material.dart';

class GameTimer extends StatelessWidget {
  final int seconds;
  final bool isCountdown;
  
  const GameTimer({
    Key? key,
    required this.seconds,
    required this.isCountdown,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    final timeString = '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
    
    final isWarning = isCountdown && seconds <= 30;
    final color = isWarning ? Colors.red : Colors.white;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isCountdown ? Icons.hourglass_bottom : Icons.timer,
            color: color,
            size: 24,
          ),
          const SizedBox(width: 8),
          Text(
            timeString,
            style: TextStyle(
              color: color,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
} 