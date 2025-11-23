import 'package:flutter/material.dart';
import 'dart:math';
import '../models/card_item.dart';

class MemoryCard extends StatefulWidget {
  final CardItem card;
  final VoidCallback onCardPressed;
  final bool animationsEnabled;
  
  const MemoryCard({
    Key? key,
    required this.card,
    required this.onCardPressed,
    this.animationsEnabled = true,
  }) : super(key: key);

  @override
  State<MemoryCard> createState() => _MemoryCardState();
}

class _MemoryCardState extends State<MemoryCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    
    if (widget.card.isFlipped) {
      _controller.value = 1.0;
    }
  }
  
  @override
  void didUpdateWidget(MemoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.card.isFlipped != oldWidget.card.isFlipped) {
      if (widget.card.isFlipped) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onCardPressed,
      child: widget.animationsEnabled
          ? _buildAnimatedCard()
          : _buildCard(),
    );
  }
  
  Widget _buildAnimatedCard() {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final angle = _animation.value * pi;
        final transform = Matrix4.identity()
          ..setEntry(3, 2, 0.001) // Perspective
          ..rotateY(angle);
        
        final scale = widget.card.scale;
        
        return Transform(
          transform: transform,
          alignment: Alignment.center,
          child: Transform.scale(
            scale: scale,
            child: Card(
              elevation: 4.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
                side: widget.card.isMatched
                    ? const BorderSide(color: Colors.green, width: 2.0)
                    : BorderSide.none,
              ),
              color: _animation.value < 0.5
                  ? widget.card.color
                  : Colors.white,
              child: Center(
                child: _animation.value < 0.5
                    ? const Icon(
                        Icons.question_mark,
                        size: 40.0,
                        color: Colors.white,
                      )
                    : Text(
                        widget.card.value,
                        style: const TextStyle(
                          fontSize: 40.0,
                        ),
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildCard() {
    return Card(
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: widget.card.isMatched
            ? const BorderSide(color: Colors.green, width: 2.0)
            : BorderSide.none,
      ),
      color: widget.card.isFlipped ? Colors.white : widget.card.color,
      child: Center(
        child: widget.card.isFlipped
            ? Text(
                widget.card.value,
                style: const TextStyle(
                  fontSize: 40.0,
                ),
              )
            : const Icon(
                Icons.question_mark,
                size: 40.0,
                color: Colors.white,
              ),
      ),
    );
  }
} 