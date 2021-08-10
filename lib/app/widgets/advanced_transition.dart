import 'package:flutter/material.dart';

class AdvancedTransition extends StatefulWidget {
  const AdvancedTransition({
    this.color = const Color(0xFFFFE306),
    required this.child,
  });

  final Color color;
  final Widget child;

  _AdvancedTransitionState createState() => _AdvancedTransitionState();
}

class _AdvancedTransitionState extends State<AdvancedTransition>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _animation;

  @override
  void initState() {
    _controller =
        AnimationController(vsync: this, duration: Duration(milliseconds: 300));
    _animation = Tween(begin: Offset(1.0, 0.0), end: Offset(0.0, 0.0))
        .animate(_controller);
    super.initState();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _controller.forward();
    return SlideTransition(
      position: _animation,
      child: widget.child,
    );
  }
}
