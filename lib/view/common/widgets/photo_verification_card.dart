import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';

/// "Verify it's you" card under the photo grid: take the verification
/// selfie, see that it is being checked, or that it matched.
class PhotoVerificationCard extends StatelessWidget {
  const PhotoVerificationCard({
    super.key,
    required this.isVerified,
    required this.isVerifying,
    required this.onTakeSelfie,
  });

  final bool isVerified;
  final bool isVerifying;
  final VoidCallback onTakeSelfie;

  @override
  Widget build(BuildContext context) {
    final String title;
    final String body;
    if (isVerifying) {
      title = StringConstants.verifyingPhoto.tr();
      body = StringConstants.verifyPhotoHint.tr();
    } else if (isVerified) {
      title = StringConstants.photoVerified.tr();
      body = StringConstants.photoVerifiedHint.tr();
    } else {
      title = StringConstants.verifyPhotoTitle.tr();
      body = StringConstants.verifyPhotoHint.tr();
    }

    return Container(
      margin: EdgeInsets.only(top: spacingLG.h),
      padding: EdgeInsets.all(spacingMD.r),
      decoration: BoxDecoration(
        color: isVerified ? AppColours.primarySubtle : AppColours.bgBodyColor,
        borderRadius: BorderRadius.circular(borderRadiusLg),
        border: Border.all(
            color: isVerified
                ? AppColours.superLikeColor
                : AppColours.borderLightColor),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36.r,
            height: 36.r,
            child: isVerifying
                ? Padding(
                    padding: EdgeInsets.all(6.r),
                    child: const CircularProgressIndicator(
                        strokeWidth: 2.5, color: AppColours.primary),
                  )
                : Icon(
                    isVerified ? Icons.verified : Icons.face_retouching_natural,
                    size: 32.r,
                    color: isVerified
                        ? AppColours.superLikeColor
                        : AppColours.primary),
          ),
          SizedBox(width: spacingMD.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: textStyleHeading(tupleTextStyle: tuplePSemiBold)),
                SizedBox(height: 2.h),
                Text(body, style: textStyleLight(tupleTextStyle: tupleSmall)),
              ],
            ),
          ),
          SizedBox(width: spacingSM.w),
          TextButton.icon(
            onPressed: isVerifying ? null : onTakeSelfie,
            icon: Icon(Icons.photo_camera_front_outlined, size: 18.r),
            label: Text(isVerified
                ? StringConstants.retakeSelfie.tr()
                : StringConstants.takeSelfie.tr()),
            style: TextButton.styleFrom(foregroundColor: AppColours.primary),
          ),
        ],
      ),
    );
  }
}
