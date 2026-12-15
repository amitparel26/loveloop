import 'dart:ui' show ImageFilter;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/like_model.dart';
import 'package:love_loop/utils/utils.dart';

class LikeGridTile extends StatelessWidget {
  const LikeGridTile({
    super.key,
    required this.like,
    required this.plan,
    required this.onTap,
    required this.onMatch,
    required this.onPass,
    this.isUnlocking = false,
  });

  final LikeModel like;
  final SubscriptionPlanType plan;
  final VoidCallback onTap;
  final VoidCallback onMatch;
  final VoidCallback onPass;
  final bool isUnlocking;

  @override
  Widget build(BuildContext context) {
    final user = like.fromUser;
    final locked = !like.isUnlocked;

    Widget photo = CustomNetworkImage(url: user?.mainPhoto);
    if (locked) {
      // NOTE: the real server should not send identifying data for locked
      // likes; the blur is only the visual layer.
      photo = ImageFiltered(
        imageFilter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: photo,
      );
    }

    return GestureDetector(
      onTap: isUnlocking ? null : onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadiusLg),
        child: Stack(
          fit: StackFit.expand,
          children: [
            photo,
            Container(
                decoration:
                    BoxDecoration(gradient: AppColours.cardShadeGradient)),

            if (like.isSuperLike)
              Positioned(
                top: spacingSM.h,
                left: spacingSM.w,
                child: Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: spacingSM.w, vertical: 3.h),
                  decoration: BoxDecoration(
                    color: AppColours.superLikeColor,
                    borderRadius: BorderRadius.circular(borderRadiusMax),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.star_rounded, color: Colors.white, size: 12.r),
                      SizedBox(width: 2.w),
                      Text(StringConstants.superLikedYou.tr(),
                          style: textStyleWhite(
                              tupleTextStyle: tupleExtraSmallSemiBold)),
                    ],
                  ),
                ),
              ),

            Positioned(
              left: spacingSM.w,
              right: spacingSM.w,
              bottom: spacingSM.h,
              child: locked ? _lockedFooter() : _unlockedFooter(),
            ),

            if (isUnlocking)
              Container(
                color: Colors.black45,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(color: Colors.white),
              ),
          ],
        ),
      ),
    );
  }

  Widget _lockedFooter() {
    if (plan.canUnlockLikeIndividually) {
      return Container(
        height: commonButtonHeightSmall.h,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: AppColours.payPerMatchGradient,
          borderRadius: BorderRadius.circular(borderRadiusMax),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.lock_open_rounded, color: Colors.white, size: 16.r),
              SizedBox(width: spacingXS.w),
              Text(
                StringConstants.unlockFor.tr(
                    args: [formatPrice(SubscriptionRules.payPerMatchPrice)]),
                style: textStyleWhite(tupleTextStyle: tupleSmallSemiBold),
              ),
            ],
          ),
        ),
      );
    }
    return Center(
      child: Container(
        padding: EdgeInsets.all(spacingSM.r),
        decoration: BoxDecoration(
          gradient: AppColours.goldGradient,
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.lock, color: Colors.white, size: 18.r),
      ),
    );
  }

  Widget _unlockedFooter() {
    final user = like.fromUser;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          '${user?.firstName ?? ''}, ${user?.age ?? ''}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: textStyleWhite(tupleTextStyle: tuplePSemiBold),
        ),
        SizedBox(height: spacingX.h),
        Row(
          children: [
            Expanded(
              child: _miniButton(
                  icon: Icons.close_rounded,
                  color: AppColours.nopeColor,
                  onTap: onPass),
            ),
            SizedBox(width: spacingX.w),
            Expanded(
              child: _miniButton(
                  icon: Icons.favorite_rounded,
                  color: AppColours.likeColor,
                  onTap: onMatch),
            ),
          ],
        ),
      ],
    );
  }

  Widget _miniButton(
      {required IconData icon,
      required Color color,
      required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 34.h,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(borderRadiusMax),
        ),
        child: Icon(icon, color: color, size: 20.r),
      ),
    );
  }
}
