import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:okshort/core/theme/app_colors.dart';

// ── Public entry-point ────────────────────────────────────────────────────────

class RewardIcons extends StatelessWidget {
  const RewardIcons({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: const [
        _DiamondIcon(badge: '-52%'),
        SizedBox(width: 6),
        _GiftIcon(badge: '+1102'),
      ],
    );
  }
}

// ── Diamond icon — pulse + glow ───────────────────────────────────────────────

class _DiamondIcon extends StatefulWidget {
  final String badge;
  const _DiamondIcon({required this.badge});

  @override
  State<_DiamondIcon> createState() => _DiamondIconState();
}

class _DiamondIconState extends State<_DiamondIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _scale;
  late final Animation<double> _glow;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _scale = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 1.0, end: 1.18)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 40),
      TweenSequenceItem(
          tween: Tween(begin: 1.18, end: 1.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 60),
    ]).animate(_ctrl);

    _glow = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));

    _loop();
  }

  Future<void> _loop() async {
    while (mounted) {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) break;
      await _ctrl.forward();
      _ctrl.reset();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => _buildIcon(),
    );
  }

  Widget _buildIcon() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.scale(
          scale: _scale.value,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(9),
              boxShadow: [
                BoxShadow(
                  color: Colors.blueAccent.withValues(alpha: 0.15 + _glow.value * 0.45),
                  blurRadius: 4 + _glow.value * 12,
                  spreadRadius: _glow.value * 3,
                ),
              ],
            ),
            child: Icon(
              Icons.diamond_outlined,
              color: Color.lerp(Colors.blueAccent, const Color(0xFF80CFFF), _glow.value),
              size: 20,
            ),
          ),
        ),
        // Badge
        Positioned(
          top: -5,
          right: -6,
          child: _Badge(text: widget.badge, color: Colors.redAccent),
        ),
      ],
    );
  }
}

// ── Gift icon — shake + bounce ────────────────────────────────────────────────

class _GiftIcon extends StatefulWidget {
  final String badge;
  const _GiftIcon({required this.badge});

  @override
  State<_GiftIcon> createState() => _GiftIconState();
}

class _GiftIconState extends State<_GiftIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _angle;
  late final Animation<double> _translateY;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    // Wiggle: left → right → left → right → center
    _angle = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: -0.25)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 15),
      TweenSequenceItem(
          tween: Tween(begin: -0.25, end: 0.22)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 25),
      TweenSequenceItem(
          tween: Tween(begin: 0.22, end: -0.16)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 25),
      TweenSequenceItem(
          tween: Tween(begin: -0.16, end: 0.10)
              .chain(CurveTween(curve: Curves.easeInOut)),
          weight: 20),
      TweenSequenceItem(
          tween: Tween(begin: 0.10, end: 0.0)
              .chain(CurveTween(curve: Curves.easeIn)),
          weight: 15),
    ]).animate(_ctrl);

    // Tiny bounce up while shaking
    _translateY = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween(begin: 0.0, end: -4.0)
              .chain(CurveTween(curve: Curves.easeOut)),
          weight: 30),
      TweenSequenceItem(
          tween: Tween(begin: -4.0, end: 0.0)
              .chain(CurveTween(curve: Curves.bounceOut)),
          weight: 70),
    ]).animate(_ctrl);

    _loop();
  }

  Future<void> _loop() async {
    // Stagger so it doesn't animate at same time as diamond
    await Future.delayed(const Duration(milliseconds: 1500));
    while (mounted) {
      await Future.delayed(const Duration(seconds: 3));
      if (!mounted) break;
      await _ctrl.forward();
      _ctrl.reset();
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (_, _) => _buildIcon(),
    );
  }

  Widget _buildIcon() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.translate(
          offset: Offset(0, _translateY.value),
          child: Transform.rotate(
            angle: _angle.value,
            alignment: Alignment.bottomCenter,
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(9),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withValues(
                        alpha: 0.1 + math.sin(_ctrl.value * math.pi) * 0.3),
                    blurRadius: 6 + math.sin(_ctrl.value * math.pi) * 8,
                    spreadRadius: math.sin(_ctrl.value * math.pi) * 2,
                  ),
                ],
              ),
              child: Icon(Icons.card_giftcard, color: Colors.orange, size: 20),
            ),
          ),
        ),
        // Badge
        Positioned(
          top: -5,
          right: -8,
          child: _Badge(text: widget.badge, color: Colors.orange.shade700),
        ),
      ],
    );
  }
}

// ── Shared badge widget ───────────────────────────────────────────────────────

class _Badge extends StatelessWidget {
  final String text;
  final Color color;
  const _Badge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1.5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.5),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 8,
          fontWeight: FontWeight.w800,
          height: 1.1,
        ),
      ),
    );
  }
}
