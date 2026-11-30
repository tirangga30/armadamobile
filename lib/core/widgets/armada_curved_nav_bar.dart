import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../config/theme.dart';

class ArmadaCurvedNavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final Color? activeColor;
  final int badgeCount;

  const ArmadaCurvedNavItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    this.activeColor,
    this.badgeCount = 0,
  });
}

class ArmadaCurvedNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<ArmadaCurvedNavItem> items;
  final Color? defaultActiveColor;

  const ArmadaCurvedNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
    this.defaultActiveColor,
  });

  static const double _topOffset = 22.0;
  static const double _barHeight = 66.0;
  static const double _totalHeight = _topOffset + _barHeight;
  static const double _circleRadius = 22.0;
  static const double _notchRadius = 27.5; // 5.5px gap separating circle & bar

  @override
  Widget build(BuildContext context) {
    final isDark = AppTheme.isDark(context);
    final bgColor = AppTheme.cardBg(context);
    final borderColor = AppTheme.borderColor(context);
    final inactiveColor = AppTheme.textSub(context);
    final fallbackActiveColor = defaultActiveColor ?? AppTheme.primaryBlue;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return SizedBox(
      width: double.infinity,
      height: _totalHeight + bottomInset,
      child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final itemCount = items.length;
              final itemWidth = width / itemCount;

              return TweenAnimationBuilder<double>(
                tween: Tween<double>(end: currentIndex.toDouble()),
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                builder: (context, animatedIndex, _) {
                  final centerX = itemWidth * (animatedIndex + 0.5);
                  final activeItem = items[currentIndex.clamp(0, itemCount - 1)];
                  final activeColor = activeItem.activeColor ?? fallbackActiveColor;

                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      // Bar background with concave cradle notch
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _NotchedNavPainter(
                            centerX: centerX,
                            topOffset: _topOffset,
                            notchRadius: _notchRadius,
                            bgColor: bgColor,
                            borderColor: borderColor,
                            shadowColor: isDark
                                ? Colors.black.withValues(alpha: 0.45)
                                : Colors.black.withValues(alpha: 0.08),
                          ),
                        ),
                      ),

                      // Separate floating circle sitting above the notch gap
                      Positioned(
                        left: centerX - _circleRadius,
                        top: _topOffset - _circleRadius,
                        child: IgnorePointer(
                          child: Container(
                            width: _circleRadius * 2,
                            height: _circleRadius * 2,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: bgColor,
                              border: Border.all(
                                color: borderColor,
                                width: 1.0,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: isDark
                                      ? Colors.black.withValues(alpha: 0.45)
                                      : Colors.black.withValues(alpha: 0.10),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Icon(
                              activeItem.activeIcon,
                              size: 22,
                              color: activeColor,
                            ),
                          ),
                        ),
                      ),

                      // Interactive tab slots
                      Positioned(
                        left: 0,
                        right: 0,
                        top: _topOffset,
                        bottom: bottomInset,
                        child: Row(
                          children: List.generate(itemCount, (index) {
                            final item = items[index];
                            final isSelected = index == currentIndex;

                            return Expanded(
                              child: GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => onTap(index),
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 10, top: 8),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      if (!isSelected) ...[
                                        Stack(
                                          clipBehavior: Clip.none,
                                          children: [
                                            Icon(
                                              item.icon,
                                              size: 21,
                                              color: item.badgeCount > 0
                                                  ? AppTheme.statusDanger
                                                  : inactiveColor,
                                            ),
                                            if (item.badgeCount > 0)
                                              Positioned(
                                                right: -8,
                                                top: -5,
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                    vertical: 1,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: AppTheme.statusDanger,
                                                    borderRadius: BorderRadius.circular(10),
                                                  ),
                                                  constraints: const BoxConstraints(minWidth: 15),
                                                  child: Text(
                                                    item.badgeCount > 99
                                                        ? '99+'
                                                        : '${item.badgeCount}',
                                                    textAlign: TextAlign.center,
                                                    style: GoogleFonts.plusJakartaSans(
                                                      fontSize: 9,
                                                      fontWeight: FontWeight.w700,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        const SizedBox(height: 5),
                                      ] else ...[
                                        const Spacer(),
                                      ],
                                      Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10.5,
                                          fontWeight: isSelected
                                              ? FontWeight.w700
                                              : FontWeight.w500,
                                          color: isSelected
                                              ? AppTheme.textMain(context)
                                              : inactiveColor,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  );
                },
              );
            },
          ),
    );
  }
}

class _NotchedNavPainter extends CustomPainter {
  final double centerX;
  final double topOffset;
  final double notchRadius;
  final Color bgColor;
  final Color borderColor;
  final Color shadowColor;

  _NotchedNavPainter({
    required this.centerX,
    required this.topOffset,
    required this.notchRadius,
    required this.bgColor,
    required this.borderColor,
    required this.shadowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildPath(size);

    canvas.drawShadow(path, shadowColor, 8.0, false);

    final fillPaint = Paint()
      ..color = bgColor
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..color = borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawPath(path, strokePaint);
  }

  Path _buildPath(Size size) {
    const topCornerRadius = 16.0;
    const fillet = 9.0;

    final leftLipX = math.max(topCornerRadius, centerX - notchRadius - fillet);
    final rightLipX = math.min(size.width - topCornerRadius, centerX + notchRadius + fillet);

    // Clamp notch bounds so edge tabs never clip past corners
    final effectiveNotchLeft = math.max(topCornerRadius + 2.0, centerX - notchRadius);
    final effectiveNotchRight = math.min(size.width - topCornerRadius - 2.0, centerX + notchRadius);
    final effectiveRadius = (effectiveNotchRight - effectiveNotchLeft) / 2.0;
    final effectiveCenterX = (effectiveNotchLeft + effectiveNotchRight) / 2.0;

    final path = Path();
    // Top-left corner
    path.moveTo(0, topOffset + topCornerRadius);
    path.quadraticBezierTo(0, topOffset, topCornerRadius, topOffset);

    // Flat top to left shoulder
    if (leftLipX > topCornerRadius) {
      path.lineTo(leftLipX, topOffset);
    }

    // Smooth entry into concave circular cradle
    const arcInsetAngle = 0.22;
    final arcStartX = effectiveCenterX - effectiveRadius * math.cos(arcInsetAngle);
    final arcStartY = topOffset + effectiveRadius * math.sin(arcInsetAngle);

    path.quadraticBezierTo(
      effectiveNotchLeft - 2,
      topOffset,
      arcStartX,
      arcStartY,
    );

    // Concave cradle arc around the floating circle
    path.arcTo(
      Rect.fromCircle(
        center: Offset(effectiveCenterX, topOffset),
        radius: effectiveRadius,
      ),
      math.pi - arcInsetAngle,
      -(math.pi - 2 * arcInsetAngle),
      false,
    );

    // Smooth exit back to flat top
    path.quadraticBezierTo(
      effectiveNotchRight + 2,
      topOffset,
      rightLipX,
      topOffset,
    );

    // Flat top to top-right corner
    if (rightLipX < size.width - topCornerRadius) {
      path.lineTo(size.width - topCornerRadius, topOffset);
    }
    path.quadraticBezierTo(size.width, topOffset, size.width, topOffset + topCornerRadius);

    // Flush edge-to-edge right, bottom, and left edges
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);

    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant _NotchedNavPainter oldDelegate) {
    return oldDelegate.centerX != centerX ||
        oldDelegate.bgColor != bgColor ||
        oldDelegate.borderColor != borderColor;
  }
}
