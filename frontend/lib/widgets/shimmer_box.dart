import 'package:flutter/material.dart';

class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    required this.height,
    required this.widthFactor,
  });

  final double height;
  final double widthFactor;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widget.widthFactor,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Container(
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: LinearGradient(
                begin: Alignment(-1 + (_controller.value * 2), -0.3),
                end: Alignment(1 + (_controller.value * 2), 0.3),
                colors: const [
                  Color(0xFFE8EEF2),
                  Color(0xFFF8FBFD),
                  Color(0xFFE8EEF2),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

