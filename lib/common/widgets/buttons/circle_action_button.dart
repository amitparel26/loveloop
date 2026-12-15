import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/config/styles.dart';

/// Round swipe action button (rewind / nope / super like / like / boost)
class CircleActionButton extends StatelessWidget {
  const CircleActionButton({
    super.key,
    required this.icon,
    required this.color,
    this.onTap,
    this.size = 56,
    this.iconSize,
    this.isLocked = false,
  });

  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final double size;
  final double? iconSize;

  /// shows a small lock for premium-only actions
  final bool isLocked;

  @override
  Widget build(BuildContext context) {
    final double s = size.r;
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: s,
            height: s,
            decoration: BoxDecoration(
              color: AppColours.colorWhite,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.10),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: color, size: iconSize?.r ?? s * 0.5),
          ),
          if (isLocked)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: EdgeInsets.all(3.r),
                decoration: BoxDecoration(
                  gradient: AppColours.goldGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.lock, size: 11.r, color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
