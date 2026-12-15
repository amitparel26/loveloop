import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/buttons/circle_action_button.dart';
import 'package:love_loop/common/widgets/custom_chip.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/view_models/discover_provider.dart';

class ProfileDetailsView extends StatefulWidget {
  const ProfileDetailsView({super.key});

  @override
  State<ProfileDetailsView> createState() => _ProfileDetailsViewState();
}

class _ProfileDetailsViewState extends State<ProfileDetailsView> {
  int _photoIndex = 0;

  @override
  Widget build(BuildContext context) {
    final args =
        ModalRoute.of(context)!.settings.arguments as ProfileDetailsArgs;
    final p = args.profile;
    final showSwipeActions = args.fromDiscover || args.likeId != null;
    final photoHeight = (ResponsiveUtils.height(context) * 0.6)
        .clamp(320.0, 640.0)
        .toDouble();

    return Scaffold(
      backgroundColor: AppColours.colorWhite,
      body: Stack(
        children: [
          ResponsiveCenter(
            maxWidth: 640,
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: photoHeight,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        PageView.builder(
                          itemCount: p.photos.isEmpty ? 1 : p.photos.length,
                          onPageChanged: (i) =>
                              setState(() => _photoIndex = i),
                          itemBuilder: (_, i) => CustomNetworkImage(
                              url: p.photos.isEmpty ? null : p.photos[i]),
                        ),
                        if (p.photos.length > 1)
                          Positioned(
                            top: MediaQuery.paddingOf(context).top + 8,
                            left: spacingSM.w,
                            right: spacingSM.w,
                            child: Row(
                              children: List.generate(
                                p.photos.length,
                                (i) => Expanded(
                                  child: Container(
                                    height: 4,
                                    margin:
                                        EdgeInsets.symmetric(horizontal: 2.w),
                                    decoration: BoxDecoration(
                                      color: i == _photoIndex
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(
                                          borderRadiusMax),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(child: _Details(profile: p)),
                SliverToBoxAdapter(
                    child: SizedBox(height: showSwipeActions ? 120.h : 40.h)),
              ],
            ),
          ),

          // close
          Positioned(
            top: MediaQuery.paddingOf(context).top + 18,
            right: spacingLG.w,
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              child: Container(
                padding: EdgeInsets.all(spacingSM.r),
                decoration: BoxDecoration(
                  gradient: AppColours.brandGradient,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.arrow_downward,
                    color: Colors.white, size: 22.r),
              ),
            ),
          ),

          if (showSwipeActions)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.paddingOf(context).bottom + spacingLG.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleActionButton(
                    icon: Icons.close_rounded,
                    color: AppColours.nopeColor,
                    size: 60,
                    onTap: () => Navigator.of(context).pop(SwipeAction.nope),
                  ),
                  if (args.fromDiscover) ...[
                    SizedBox(width: spacingXL.w),
                    CircleActionButton(
                      icon: Icons.star_rounded,
                      color: AppColours.superLikeColor,
                      size: 48,
                      onTap: () =>
                          Navigator.of(context).pop(SwipeAction.superLike),
                    ),
                  ],
                  SizedBox(width: spacingXL.w),
                  CircleActionButton(
                    icon: Icons.favorite_rounded,
                    color: AppColours.likeColor,
                    size: 60,
                    onTap: () => Navigator.of(context).pop(SwipeAction.like),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.profile});

  final UserProfileModel profile;

  Widget _line(IconData icon, String text) => Padding(
        padding: EdgeInsets.only(bottom: spacingX.h),
        child: Row(
          children: [
            Icon(icon, size: 18.r, color: AppColours.textLightColor),
            SizedBox(width: spacingSM.w),
            Expanded(
                child: Text(text,
                    style: textStyleParagraph(tupleTextStyle: tuplePRegular))),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    final p = profile;
    return Padding(
      padding: EdgeInsets.all(spacingXL.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Flexible(
                child: Text('${p.firstName}, ${p.age}',
                    style: textStyleHeading(tupleTextStyle: tupleHeading3)),
              ),
              if (p.isVerified) ...[
                SizedBox(width: spacingSM.w),
                Icon(Icons.verified,
                    color: AppColours.superLikeColor, size: 24.r),
              ],
            ],
          ),
          SizedBox(height: spacingMD.h),
          if (p.workLine.isNotEmpty) _line(Icons.work_outline, p.workLine),
          if ((p.school ?? '').isNotEmpty) _line(Icons.school_outlined, p.school!),
          if ((p.city ?? '').isNotEmpty)
            _line(Icons.home_outlined, p.city!),
          if (p.distanceKm != null)
            _line(
                Icons.location_on_outlined,
                StringConstants.kmAway
                    .tr(args: [p.distanceKm!.round().toString()])),
          if ((p.bio ?? '').isNotEmpty) ...[
            Divider(height: spacing3XL.h, color: AppColours.borderSubtleLightColor),
            Text(StringConstants.aboutMe.tr(),
                style: textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
            SizedBox(height: spacingSM.h),
            Text(p.bio!,
                style: textStyleParagraph(
                    tupleTextStyle: tuplePRegular, height: 1.5)),
          ],
          if (p.interests.isNotEmpty) ...[
            Divider(height: spacing3XL.h, color: AppColours.borderSubtleLightColor),
            Text(StringConstants.interests.tr(),
                style: textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
            SizedBox(height: spacingMD.h),
            Wrap(
              spacing: spacingSM.w,
              runSpacing: spacingSM.h,
              children: p.interests
                  .map((i) => CustomChip(label: i, isSelected: true))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }
}
