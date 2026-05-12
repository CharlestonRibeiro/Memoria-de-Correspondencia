import 'dart:math';
import 'package:flutter/material.dart';
import '../../../data/models/card_model.dart';

class MemoryCard extends StatefulWidget {
  final CardModel card;
  final VoidCallback onTap;

  const MemoryCard({super.key, required this.card, required this.onTap});

  @override
  State<MemoryCard> createState() => _MemoryCardState();
}

class _MemoryCardState extends State<MemoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _showFront = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
    _showFront = widget.card.isFlipped || widget.card.isMatched;
    if (_showFront) _controller.value = 1;
  }

  @override
  void didUpdateWidget(MemoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    final shouldShow = widget.card.isFlipped || widget.card.isMatched;
    if (shouldShow != _showFront) {
      if (shouldShow) {
        _controller.forward().then((_) => setState(() => _showFront = true));
      } else {
        _controller.reverse().then((_) => setState(() => _showFront = false));
      }
      _showFront = shouldShow;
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
      onTap: widget.onTap,
      child: AnimatedBuilder(
        animation: _animation,
        builder: (_, __) {
          final angle = _animation.value * pi;
          final isFront = angle > pi / 2;
          final displayAngle = isFront ? angle - pi : angle;

          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(displayAngle),
            child: isFront ? _front() : _back(),
          );
        },
      ),
    );
  }

  Widget _front() {
    return _CardFace(
      color: widget.card.color,
      child: Icon(widget.card.icon, size: 36, color: Colors.white),
    );
  }

  Widget _back() {
    return _CardFace(
      color: const Color(0xFF2D2D3A),
      child: const Icon(Icons.grid_4x4, size: 32, color: Color(0xFF4A4A5A)),
    );
  }
}

class _CardFace extends StatelessWidget {
  final Color color;
  final Widget child;

  const _CardFace({required this.color, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Center(child: child),
    );
  }
}
