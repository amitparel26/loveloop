import 'package:flutter/material.dart';
import 'package:love_loop/constants/app_constants.dart';

/// Helpers that keep Love Loop usable from a 320dp phone up to a foldable
/// or small tablet. ScreenUtil (430x932 design) handles scaling; this class
/// handles the cases scaling alone gets wrong.
class ResponsiveUtils {
  ResponsiveUtils._();

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width;

  static double height(BuildContext context) =>
      MediaQuery.sizeOf(context).height;

  /// iPhone SE, small Androids
  static bool isSmallPhone(BuildContext context) => width(context) < 360;

  /// foldables / tablets
  static bool isLargeScreen(BuildContext context) => width(context) >= 600;

  static bool isShortScreen(BuildContext context) => height(context) < 700;

  /// grid columns for the Likes / Matches grids
  static int gridColumns(BuildContext context) {
    final w = width(context);
    if (w >= 900) return 4;
    if (w >= 600) return 3;
    return 2;
  }

  /// Height of the swipe card so the action buttons always fit underneath.
  static double swipeCardHeight(BuildContext context,
      {double reservedHeight = 220}) {
    final h = height(context) - reservedHeight;
    return h.clamp(380.0, 720.0).toDouble();
  }

  /// Stop very large accessibility font sizes from breaking layouts while
  /// still honouring the user's setting up to 1.3x.
  static Widget clampTextScale(BuildContext context, Widget? child) {
    final mq = MediaQuery.of(context);
    final scale = mq.textScaler.clamp(minScaleFactor: 0.85, maxScaleFactor: 1.3);
    return MediaQuery(
      data: mq.copyWith(textScaler: scale),
      child: child ?? const SizedBox.shrink(),
    );
  }
}

/// Centres content and caps its width on large screens so forms and cards do
/// not stretch edge to edge on tablets.
class ResponsiveCenter extends StatelessWidget {
  const ResponsiveCenter(
      {super.key, required this.child, this.maxWidth = maxContentWidth});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // heightFactor 1 => wraps its child's height, so it also works inside
    // bottom sheets and dialogs
    return Center(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: child,
      ),
    );
  }
}
