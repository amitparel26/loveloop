import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/custom_chip.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/user_profile_model.dart';

class SwipeCard extends StatefulWidget {
  const SwipeCard({
    super.key,
    required this.profile,
    this.likeProgress = 0,
    this.superProgress = 0,
    this.onInfoTap,
  });

  final UserProfileModel profile;

  /// -1 (nope) .. 1 (like)
  final double likeProgress;

  /// 0 .. 1 (super like)
  final double superProgress;
  final VoidCallback? onInfoTap;

  @override
  State<SwipeCard> createState() => _SwipeCardState();
}

class _SwipeCardState extends State<SwipeCard> {
  int _photoIndex = 0;

  void _onTapUp(TapUpDetails details, double width) {
    final photos = widget.profile.photos;
    if (photos.length < 2) return;
    setState(() {
      if (details.localPosition.dx > width / 2) {
        _photoIndex = (_photoIndex + 1).clamp(0, photos.length - 1).toInt();
      } else {
        _photoIndex = (_photoIndex - 1).clamp(0, photos.length - 1).toInt();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.profile;
    final photos = p.photos;

    return LayoutBuilder(builder: (context, constraints) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(borderRadiusXL),
        child: Container(
          decoration: BoxDecoration(
            color: AppColours.bgDarkColor,
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withValues(alpha: 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 6)),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              GestureDetector(
                onTapUp: (d) => _onTapUp(d, constraints.maxWidth),
                child: CustomNetworkImage(
                  url: photos.isNotEmpty ? photos[_photoIndex] : null,
                ),
              ),

              // photo indicator bars
              if (photos.length > 1)
                Positioned(
                  top: spacingSM.h,
                  left: spacingSM.w,
                  right: spacingSM.w,
                  child: Row(
                    children: List.generate(
                      photos.length,
                      (i) => Expanded(
                        child: Container(
                          height: 4,
                          margin: EdgeInsets.symmetric(horizontal: 2.w),
                          decoration: BoxDecoration(
                            color: i == _photoIndex
                                ? Colors.white
                                : Colors.white.withValues(alpha: 0.4),
                            borderRadius:
                                BorderRadius.circular(borderRadiusMax),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // bottom info
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: GestureDetector(
                  onTap: widget.onInfoTap,
                  child: Container(
                    padding: EdgeInsets.fromLTRB(
                        spacingLG.w, spacing5XL.h, spacingLG.w, spacingLG.h),
                    decoration:
                        BoxDecoration(gradient: AppColours.cardShadeGradient),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Flexible(
                              child: Text(
                                p.firstName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textStyleWhite(
                                    tupleTextStyle: tupleHeading3),
                              ),
                            ),
                            SizedBox(width: spacingSM.w),
                            Text('${p.age}',
                                style: textStyleWhite(
                                    tupleTextStyle: tupleHeading5)),
                            if (p.isVerified) ...[
                              SizedBox(width: spacingX.w),
                              Icon(Icons.verified,
                                  color: AppColours.superLikeColor,
                                  size: 22.r),
                            ],
                            const Spacer(),
                            if (widget.onInfoTap != null)
                              Container(
                                padding: EdgeInsets.all(spacingXS.r),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.25),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.arrow_upward,
                                    color: Colors.white, size: 18.r),
                              ),
                          ],
                        ),
                        SizedBox(height: spacingXS.h),
                        if (p.workLine.isNotEmpty)
                          _infoLine(Icons.work_outline, p.workLine),
                        if (p.distanceKm != null)
                          _infoLine(
                              Icons.location_on_outlined,
                              StringConstants.kmAway.tr(
                                  args: [p.distanceKm!.round().toString()])),
                        if (p.interests.isNotEmpty) ...[
                          SizedBox(height: spacingSM.h),
                          Wrap(
                            spacing: spacingX.w,
                            runSpacing: spacingX.h,
                            children: p.interests
                                .take(3)
                                .map((i) => CustomChip(label: i, dark: true))
                                .toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),

              // swipe stamps
              if (widget.likeProgress > 0.05)
                _Stamp(
                  text: StringConstants.likeLabel.tr(),
                  color: AppColours.likeColor,
                  opacity: widget.likeProgress,
                  alignment: Alignment.topLeft,
                  angle: -0.35,
                ),
              if (widget.likeProgress < -0.05)
                _Stamp(
                  text: StringConstants.nopeLabel.tr(),
                  color: AppColours.nopeColor,
                  opacity: -widget.likeProgress,
                  alignment: Alignment.topRight,
                  angle: 0.35,
                ),
              if (widget.superProgress > 0.05 &&
                  widget.likeProgress.abs() < 0.4)
                _Stamp(
                  text: StringConstants.superLabel.tr(),
                  color: AppColours.superLikeColor,
                  opacity: widget.superProgress,
                  alignment: Alignment.bottomCenter,
                  angle: -0.15,
                ),
            ],
          ),
        ),
      );
    });
  }

  Widget _infoLine(IconData icon, String text) {
    return Padding(
      padding: EdgeInsets.only(top: 2.h),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 16.r),
          SizedBox(width: spacingX.w),
          Flexible(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textStyleWhite(tupleTextStyle: tuplePRegular)),
          ),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp({
    required this.text,
    required this.color,
    required this.opacity,
    required this.alignment,
    required this.angle,
  });

  final String text;
  final Color color;
  final double opacity;
  final Alignment alignment;
  final double angle;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: Padding(
        padding: EdgeInsets.symmetric(
            horizontal: spacing2XL.w, vertical: spacing6XL.h),
        child: Opacity(
          opacity: opacity.clamp(0.0, 1.0).toDouble(),
          child: Transform.rotate(
            angle: angle,
            child: Container(
              padding: EdgeInsets.symmetric(
                  horizontal: spacingMD.w, vertical: spacingXS.h),
              decoration: BoxDecoration(
                border: Border.all(color: color, width: 4),
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              child: Text(
                text,
                style: TextStyle(
                  color: color,
                  fontSize: 36.sp,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
