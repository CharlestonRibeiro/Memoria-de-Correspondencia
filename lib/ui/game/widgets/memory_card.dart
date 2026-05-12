import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../data/models/card_model.dart';
import 'formatted_text.dart';

class MemoryCard extends StatefulWidget {
  final CardModel card;
  final VoidCallback onTap;
  final String? Function(String filename)? resolveImagePath;

  const MemoryCard({
    super.key,
    required this.card,
    required this.onTap,
    this.resolveImagePath,
  });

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
      _showFront = shouldShow;
      if (shouldShow) {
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
    final filename = widget.card.imageFilename;
    final imagePath = filename != null ? widget.resolveImagePath?.call(filename) : null;

    return _CardFace(
      color: widget.card.subjectColor,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: imagePath != null && File(imagePath).existsSync()
            ? _ImageContent(imagePath: imagePath, content: widget.card.content)
            : FormattedText(
                widget.card.content,
                baseStyle: const TextStyle(color: Colors.white, fontSize: 13),
              ),
      ),
    );
  }

  Widget _back() {
    return _CardFace(
      color: widget.card.subjectColor.withValues(alpha: 0.25),
      border: Border.all(color: widget.card.subjectColor, width: 2),
      child: Icon(
        Icons.style_rounded,
        size: 28,
        color: widget.card.subjectColor.withValues(alpha: 0.6),
      ),
    );
  }
}

class _ImageContent extends StatelessWidget {
  final String imagePath;
  final String content;
  const _ImageContent({required this.imagePath, required this.content});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.file(
              File(imagePath),
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.broken_image_outlined, color: Colors.white54),
            ),
          ),
        ),
        if (content.isNotEmpty) ...[
          const SizedBox(height: 4),
          FormattedText(
            content,
            baseStyle: const TextStyle(color: Colors.white70, fontSize: 11),
          ),
        ],
      ],
    );
  }
}

class _CardFace extends StatelessWidget {
  final Color color;
  final Widget child;
  final BoxBorder? border;

  const _CardFace({required this.color, required this.child, this.border});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
        border: border,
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
