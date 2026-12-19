import 'dart:math' as math;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'motion_widgets.dart';

/// Dawn Chapter 画布：暖米色纸底 + 仅位于 Hero 上方的三团柔和晨光晕（桃 / 雾蓝 / 薄荷）
class AmbientMeshBackground extends StatelessWidget {
  final Widget child;
  final bool showHaze;
  const AmbientMeshBackground({
    super.key,
    required this.child,
    this.showHaze = true,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return Stack(
      children: [
        Container(color: context.inkCanvas),
        if (showHaze) ...[
          Positioned(
            top: -110,
            left: -90,
            child: _HazeDisc(
              size: 360,
              color: isDark
                  ? AppColors.darkHazePeach.withAlpha(140)
                  : AppColors.orbRose.withAlpha(165),
            ),
          ),
          Positioned(
            top: 90,
            left: -120,
            child: _HazeDisc(
              size: 340,
              color: isDark
                  ? AppColors.darkHazeMist.withAlpha(155)
                  : AppColors.orbSky.withAlpha(190),
            ),
          ),
          Positioned(
            top: -40,
            right: -110,
            child: _HazeDisc(
              size: 360,
              color: isDark
                  ? AppColors.darkHazeMint.withAlpha(135)
                  : AppColors.orbPeach.withAlpha(185),
            ),
          ),
        ],
        child,
      ],
    );
  }
}

class _HazeDisc extends StatelessWidget {
  final double size;
  final Color color;
  const _HazeDisc({required this.size, required this.color});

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

/// Dawn Chapter 奶油纸卡（#FFFDFA + 温暖褐色微阴影，无廉价灰边与过度毛玻璃）
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? tint;
  final double radius;

  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.tint,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: tint ?? context.inkCard,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder.withAlpha(190)
              : AppColors.borderWarm.withAlpha(160),
          width: 0.7,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? Colors.black : AppColors.warmShadow)
                .withAlpha(isDark ? 95 : 16),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );

    if (onTap == null) return box;
    return SpringTap(onTap: onTap, child: box);
  }
}

/// 兼容旧命名
class BumpCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final double radius;

  const BumpCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.onTap,
    this.color,
    this.radius = 26,
  });

  @override
  Widget build(BuildContext context) => GlassCard(
        padding: padding,
        onTap: onTap,
        tint: color,
        radius: radius,
        child: child,
      );
}

/// Dawn Chapter 墨黑主操作胶囊按钮（每个视觉区最多一个主操作）
class InkPillButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool trailingChevron;
  final VoidCallback? onTap;
  final double height;

  const InkPillButton({
    super.key,
    required this.label,
    this.icon,
    this.trailingChevron = false,
    this.onTap,
    this.height = 48,
  });

  @override
  Widget build(BuildContext context) {
    final bg = context.inkPillBg;
    final fg = context.inkPillFg;
    return SpringTap(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: AppColors.warmShadow.withAlpha(context.isDarkMode ? 0 : 28),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 7),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            if (trailingChevron) ...[
              const SizedBox(width: 5),
              Icon(CupertinoIcons.chevron_right, size: 13, color: fg),
            ],
          ],
        ),
      ),
    );
  }
}

/// 52pt 奶油圆钮（用于返回 / 设置 / 添加 / 分享）
class CreamCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;
  final double size;
  final String? tooltip;

  const CreamCircleButton({
    super.key,
    required this.icon,
    this.onTap,
    this.size = 44,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final btn = SpringTap(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.inkCard,
          shape: BoxShape.circle,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.borderWarm,
            width: 0.7,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : AppColors.warmShadow)
                  .withAlpha(isDark ? 90 : 20),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Icon(icon, size: size * 0.42, color: context.inkPrimary),
      ),
    );
    if (tooltip == null) return btn;
    return Tooltip(message: tooltip!, child: btn);
  }
}

/// Dawn Chapter 招牌「孕周刻度尺」（精细 1pt 刻度 + 桃色已过 + 炽橙当前游标）
class WeekRuler extends StatelessWidget {
  final int currentWeek;
  final int totalWeeks;
  final String leftLabel;
  final String rightLabel;
  final int tickCount;

  const WeekRuler({
    super.key,
    required this.currentWeek,
    this.totalWeeks = 40,
    required this.leftLabel,
    required this.rightLabel,
    this.tickCount = 48,
  });

  @override
  Widget build(BuildContext context) {
    final fraction = (currentWeek / totalWeeks).clamp(0.0, 1.0);
    final isDark = context.isDarkMode;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: fraction),
          duration: const Duration(milliseconds: 520),
          curve: Curves.easeOutCubic,
          builder: (_, val, __) => SizedBox(
            width: double.infinity,
            height: 34,
            child: CustomPaint(
              painter: _TickRulerPainter(
                progress: val,
                tickCount: tickCount,
                readColor: isDark ? AppColors.darkTickRead : AppColors.tickRead,
                unreadColor: isDark ? AppColors.darkTick : AppColors.tick,
                emberColor: AppColors.ember,
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                leftLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: context.inkPrimary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                rightLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: TextStyle(
                  fontSize: 12.5,
                  color: context.inkSecondary,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TickRulerPainter extends CustomPainter {
  final double progress;
  final int tickCount;
  final Color readColor;
  final Color unreadColor;
  final Color emberColor;

  _TickRulerPainter({
    required this.progress,
    required this.tickCount,
    required this.readColor,
    required this.unreadColor,
    required this.emberColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final baseY = size.height - 2;
    final activeX = size.width * progress;

    for (var i = 0; i <= tickCount; i++) {
      final x = size.width * (i / tickCount);
      final isMajor = i % 6 == 0;
      final h = isMajor ? 20.0 : 12.0;
      final isRead = x <= activeX;
      final paint = Paint()
        ..color = isRead
            ? readColor.withAlpha(isMajor ? 245 : 195)
            : unreadColor.withAlpha(isMajor ? 225 : 175)
        ..strokeWidth = isMajor ? 1.2 : 1.0
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(Offset(x, baseY), Offset(x, baseY - h), paint);
    }

    // Current position ember line + downward caret triangle
    final linePaint = Paint()
      ..color = emberColor
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(activeX, baseY), Offset(activeX, baseY - 24), linePaint);

    final caret = Path()
      ..moveTo(activeX - 5.5, baseY - 31)
      ..lineTo(activeX + 5.5, baseY - 31)
      ..lineTo(activeX, baseY - 24)
      ..close();
    canvas.drawPath(caret, Paint()..color = emberColor);
  }

  @override
  bool shouldRepaint(covariant _TickRulerPainter old) =>
      old.progress != progress || old.readColor != readColor;
}

/// Dawn Chapter 招牌「发光章节封面」（替代通用渐变方块，带书脊阴影与半日/月相几何插画）
class DawnCoverArt extends StatelessWidget {
  final int week;
  final String subtitle;
  final double width;

  const DawnCoverArt({
    super.key,
    required this.week,
    required this.subtitle,
    this.width = 148,
  });

  @override
  Widget build(BuildContext context) {
    final height = width * 1.32;
    final edgeRadius = width * 0.055;
    final isDark = context.isDarkMode;

    // 孕早期晨桃 → 孕中期雾蓝 → 孕晚期暖金
    final List<Color> stops = week <= 13
        ? const [Color(0xFFF6C2A0), Color(0xFFF2D9C7), Color(0xFFCDE0EB)]
        : week <= 27
            ? const [Color(0xFFF4B99B), Color(0xFFE7DCD3), Color(0xFFBFDBE6)]
            : const [Color(0xFFEBB08A), Color(0xFFF2DCC6), Color(0xFFCADEC8)];

    final titleInk = isDark ? const Color(0xFF3E2D20) : const Color(0xFF5A4030);

    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.horizontal(
          left: const Radius.circular(2),
          right: Radius.circular(edgeRadius),
        ),
        gradient: LinearGradient(
          colors: stops,
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        boxShadow: [
          BoxShadow(
            color: stops.first.withAlpha(isDark ? 95 : 145),
            blurRadius: width * 0.22,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: AppColors.warmShadow.withAlpha(isDark ? 80 : 32),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        children: [
          // 柔和书脊暗边
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: math.max(5, width * 0.055),
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius:
                    const BorderRadius.horizontal(left: Radius.circular(2)),
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withAlpha(26),
                    Colors.black.withAlpha(0),
                  ],
                ),
              ),
            ),
          ),
          // 极简半日与水波纹插画
          Positioned.fill(
            child: CustomPaint(
              painter: _CoverMotifPainter(accent: stops.first),
            ),
          ),
          // 居中封面文字
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: height * 0.14),
                  Text(
                    '第 $week 周',
                    style: AppType.serif(
                      width * 0.155,
                      color: titleInk,
                      weight: FontWeight.w500,
                      letterSpacing: 0.4,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: width * 0.56,
                    height: 0.7,
                    color: titleInk.withAlpha(65),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: math.max(9.5, width * 0.072),
                      color: titleInk.withAlpha(185),
                      letterSpacing: 0.6,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // 底部小满印记
          Positioned(
            bottom: height * 0.08,
            left: 0,
            right: 0,
            child: Text(
              'XIAOMAN BUMP',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: math.max(7.5, width * 0.055),
                letterSpacing: 1.5,
                fontWeight: FontWeight.w500,
                color: titleInk.withAlpha(135),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CoverMotifPainter extends CustomPainter {
  final Color accent;
  _CoverMotifPainter({required this.accent});

  @override
  void paint(Canvas canvas, Size size) {
    final horizonY = size.height * 0.46;
    final sunRadius = size.width * 0.21;
    final sunRect = Rect.fromCircle(
      center: Offset(size.width / 2, horizonY),
      radius: sunRadius,
    );
    canvas.drawArc(
      sunRect,
      math.pi,
      math.pi,
      true,
      Paint()..color = const Color(0xFFEE8953).withAlpha(135),
    );

    final linePaint = Paint()
      ..color = Colors.white.withAlpha(120)
      ..strokeWidth = 0.8;
    for (var i = 0; i < 4; i++) {
      final y = horizonY + 14 + i * 10;
      canvas.drawLine(
        Offset(size.width * 0.2, y),
        Offset(size.width * 0.8, y),
        linePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CoverMotifPainter old) => old.accent != accent;
}

/// 底部栏右侧的「珍珠 AI 星球球体」（直达 AI 助手）
class PearlAiOrb extends StatelessWidget {
  final VoidCallback onTap;
  final double size;

  const PearlAiOrb({super.key, required this.onTap, this.size = 56});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    return SpringTap(
      onTap: onTap,
      scaleDown: 0.92,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            center: const Alignment(-0.3, -0.35),
            radius: 0.95,
            colors: isDark
                ? const [
                    Color(0xFF4C3C32),
                    Color(0xFF2E333C),
                    Color(0xFF25322C),
                  ]
                : const [
                    Color(0xFFFFFFFF),
                    Color(0xFFF6D7C2),
                    Color(0xFFDCE6EE),
                    Color(0xFFD9EBE1),
                  ],
          ),
          border: Border.all(
            color: isDark
                ? Colors.white.withAlpha(45)
                : Colors.white.withAlpha(240),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.orbRose.withAlpha(isDark ? 45 : 140),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Icon(
          CupertinoIcons.sparkles,
          size: size * 0.36,
          color: isDark ? AppColors.darkTextPrimary : AppColors.inkPill,
        ),
      ),
    );
  }
}

/// Dawn Chapter 衬线小标题（常规字重，右侧淡灰附注）
class SectionHeader extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  const SectionHeader({
    super.key,
    required this.title,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppType.serif(
              20,
              color: context.inkPrimary,
              letterSpacing: -0.2,
            ),
          ),
        ),
        if (actionLabel != null)
          GestureDetector(
            onTap: onAction,
            child: Text(
              actionLabel!,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: onAction != null ? AppColors.ember : context.inkMuted,
              ),
            ),
          ),
      ],
    );
  }
}

class StatusPill extends StatelessWidget {
  final String text;
  final Color textColor;
  final Color bgColor;

  const StatusPill({
    super.key,
    required this.text,
    required this.textColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Dawn Chapter 分段切换条（暖灰轨道 + 墨黑胶囊滑块）
class SoftSegmentedSwitch<T> extends StatelessWidget {
  final List<(T, String)> items;
  final T selected;
  final ValueChanged<T> onChanged;

  const SoftSegmentedSwitch({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3.5),
      decoration: BoxDecoration(
        color: context.inkChip,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: items.map((item) {
          final isActive = item.$1 == selected;
          return Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onChanged(item.$1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isActive ? context.inkPillBg : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  item.$2,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                    color: isActive ? context.inkPillFg : context.inkSecondary,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
