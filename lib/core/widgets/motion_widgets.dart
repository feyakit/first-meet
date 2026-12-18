import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

/// iOS 级弹性按压微交互（替代生硬的默认灰色波纹）
class SpringTap extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;
  final bool haptic;

  const SpringTap({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.965,
    this.haptic = true,
  });

  @override
  State<SpringTap> createState() => _SpringTapState();
}

class _SpringTapState extends State<SpringTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: widget.onTap == null ? null : (_) => setState(() => _pressed = true),
      onTapUp: widget.onTap == null
          ? null
          : (_) {
              setState(() => _pressed = false);
              if (widget.haptic) HapticFeedback.selectionClick();
              widget.onTap?.call();
            },
      onTapCancel: widget.onTap == null ? null : () => setState(() => _pressed = false),
      child: AnimatedScale(
        scale: _pressed ? widget.scaleDown : 1.0,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}

/// 缓慢呼吸漂移的弥散光晕背景（让毛玻璃界面真正“活”起来）
class BreathingMeshBackground extends StatefulWidget {
  final Widget child;
  const BreathingMeshBackground({super.key, required this.child});

  @override
  State<BreathingMeshBackground> createState() => _BreathingMeshBackgroundState();
}

class _BreathingMeshBackgroundState extends State<BreathingMeshBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Stack(
      children: [
        Container(color: isDark ? AppColors.darkBg : AppColors.bgCream),
        AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) {
            final t = _ctrl.value * 2 * math.pi;
            final dx1 = math.sin(t) * 18;
            final dy1 = math.cos(t) * 14;
            final dx2 = math.cos(t * 0.8) * 16;
            final dy2 = math.sin(t * 0.8) * 18;
            return Stack(
              children: [
                Positioned(
                  top: -85 + dy1,
                  right: -65 + dx1,
                  child: _SoftOrb(
                    size: 330,
                    color: isDark
                        ? const Color(0xFFEA6B8B).withAlpha(52)
                        : AppColors.orbRose.withAlpha(125),
                  ),
                ),
                Positioned(
                  top: 60 + dy2,
                  left: -105 + dx2,
                  child: _SoftOrb(
                    size: 310,
                    color: isDark
                        ? const Color(0xFF5D8BF4).withAlpha(45)
                        : AppColors.orbSky.withAlpha(118),
                  ),
                ),
                Positioned(
                  bottom: 70 - dy1,
                  right: -85 - dx2,
                  child: _SoftOrb(
                    size: 290,
                    color: isDark
                        ? const Color(0xFFE09F46).withAlpha(32)
                        : AppColors.orbPeach.withAlpha(115),
                  ),
                ),
              ],
            );
          },
        ),
        widget.child,
      ],
    );
  }
}

class _SoftOrb extends StatelessWidget {
  final double size;
  final Color color;
  const _SoftOrb({required this.size, required this.color});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withAlpha(0)],
            stops: const [0.0, 1.0],
          ),
        ),
      ),
    );
  }
}

/// 柔和入场错峰动画（轻盈上浮 + 淡入）
class FadeSlideIn extends StatelessWidget {
  final Widget child;
  final int delayMs;

  const FadeSlideIn({super.key, required this.child, this.delayMs = 0});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 360 + delayMs),
      curve: Curves.easeOutCubic,
      builder: (_, v, c) => Opacity(
        opacity: v,
        child: Transform.translate(
          offset: Offset(0, (1 - v) * 14),
          child: c,
        ),
      ),
      child: child,
    );
  }
}
