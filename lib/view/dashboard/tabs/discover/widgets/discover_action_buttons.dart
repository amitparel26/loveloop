import 'package:flutter/material.dart';
import 'package:love_loop/common/widgets/buttons/circle_action_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/subscription_provider.dart';
import 'package:provider/provider.dart';

/// rewind · nope · super like · like · boost
class DiscoverActionButtons extends StatelessWidget {
  const DiscoverActionButtons({
    super.key,
    required this.onRewind,
    required this.onNope,
    required this.onSuperLike,
    required this.onLike,
    required this.onBoost,
  });

  final VoidCallback onRewind;
  final VoidCallback onNope;
  final VoidCallback onSuperLike;
  final VoidCallback onLike;
  final VoidCallback onBoost;

  @override
  Widget build(BuildContext context) {
    final sub = context.watch<SubscriptionProvider>();
    final small = ResponsiveUtils.isSmallPhone(context) ||
        ResponsiveUtils.isShortScreen(context);
    final double smallSize = small ? 42 : 48;
    final double bigSize = small ? 54 : 62;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        CircleActionButton(
          icon: Icons.replay_rounded,
          color: AppColours.rewindColor,
          size: smallSize,
          isLocked: !sub.canRewind,
          onTap: onRewind,
        ),
        CircleActionButton(
          icon: Icons.close_rounded,
          color: AppColours.nopeColor,
          size: bigSize,
          onTap: onNope,
        ),
        CircleActionButton(
          icon: Icons.star_rounded,
          color: AppColours.superLikeColor,
          size: smallSize,
          onTap: onSuperLike,
        ),
        CircleActionButton(
          icon: Icons.favorite_rounded,
          color: AppColours.likeColor,
          size: bigSize,
          onTap: onLike,
        ),
        CircleActionButton(
          icon: Icons.bolt_rounded,
          color: AppColours.boostColor,
          size: smallSize,
          isLocked: !sub.isPremium,
          onTap: onBoost,
        ),
      ],
    );
  }
}
