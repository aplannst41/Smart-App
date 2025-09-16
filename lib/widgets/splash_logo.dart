import 'package:flutter/material.dart';

class SplashLogo extends StatelessWidget {
  final double size;
  final Color color;
  final Animation<double>? animation;

  const SplashLogo({
    super.key,
    this.size = 100,
    this.color = Colors.white,
    this.animation,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation ?? const AlwaysStoppedAnimation(1.0),
      builder: (context, child) {
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.8),
                color.withOpacity(0.6),
                color.withOpacity(0.4),
              ],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.3),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Center(
            child: Icon(
              Icons.analytics_outlined,
              size: size * 0.6,
              color: Colors.white,
            ),
          ),
        );
      },
    );
  }
}

class AnimatedLogo extends StatefulWidget {
  final double size;
  final Color color;

  const AnimatedLogo({
    super.key,
    this.size = 100,
    this.color = Colors.white,
  });

  @override
  State<AnimatedLogo> createState() => _AnimatedLogoState();
}

class _AnimatedLogoState extends State<AnimatedLogo>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
    ));

    _rotationAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value * 2 * 3.14159,
            child: Container(
              width: widget.size,
              height: widget.size,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    widget.color.withOpacity(0.8 + _glowAnimation.value * 0.2),
                    widget.color.withOpacity(0.6 + _glowAnimation.value * 0.2),
                    widget.color.withOpacity(0.4 + _glowAnimation.value * 0.2),
                  ],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: widget.color
                        .withOpacity(0.3 + _glowAnimation.value * 0.2),
                    blurRadius: 20 + _glowAnimation.value * 10,
                    spreadRadius: 5 + _glowAnimation.value * 5,
                  ),
                ],
              ),
              child: Center(
                child: Icon(
                  Icons.analytics_outlined,
                  size: widget.size * 0.6,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
