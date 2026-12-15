import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:love_loop/common/widgets/custom_network_image.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';

/// 3x2 grid of profile photos with add / remove — used by onboarding and
/// edit profile.
class PhotoGridEditor extends StatelessWidget {
  const PhotoGridEditor({
    super.key,
    required this.photos,
    required this.onPick,
    required this.onRemove,
    this.onSample,
    this.onMakeMain,
    this.verifiedPhoto,
  });

  final List<String> photos;
  final void Function(ImageSource source) onPick;
  final void Function(int index) onRemove;
  final VoidCallback? onSample;
  final void Function(int index)? onMakeMain;

  /// Gets a verified badge and cannot be removed (it is replaced by taking
  /// a new selfie)
  final String? verifiedPhoto;

  void _showPickerSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(StringConstants.camera.tr()),
              onTap: () {
                Navigator.pop(sheetContext);
                onPick(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(StringConstants.gallery.tr()),
              onTap: () {
                Navigator.pop(sheetContext);
                onPick(ImageSource.gallery);
              },
            ),
            if (FlavorsConfig.isMock && onSample != null)
              ListTile(
                leading: const Icon(Icons.auto_awesome_outlined),
                title: const Text('Sample photo (demo)'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  onSample!();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: maxProfilePhotos,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: spacingMD.w,
        mainAxisSpacing: spacingMD.w,
        childAspectRatio: 2 / 3,
      ),
      itemBuilder: (context, index) {
        final hasPhoto = index < photos.length;
        if (!hasPhoto) {
          return GestureDetector(
            onTap: () => _showPickerSheet(context),
            child: Container(
              decoration: BoxDecoration(
                color: AppColours.bgBodyColor,
                borderRadius: BorderRadius.circular(borderRadiusMd),
                border: Border.all(color: AppColours.borderLightColor),
              ),
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(spacingXS.r),
                  decoration: BoxDecoration(
                      gradient: AppColours.brandGradient,
                      shape: BoxShape.circle),
                  child: Icon(Icons.add, color: Colors.white, size: 20.r),
                ),
              ),
            ),
          );
        }
        final isVerified = photos[index] == verifiedPhoto;
        return GestureDetector(
          onTap: onMakeMain != null && index != 0
              ? () => onMakeMain!(index)
              : null,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CustomNetworkImage(
                url: photos[index],
                borderRadius: BorderRadius.circular(borderRadiusMd),
              ),
              if (index == 0)
                Positioned(
                  left: spacingXS,
                  bottom: spacingXS,
                  child: Container(
                    padding: EdgeInsets.symmetric(
                        horizontal: spacingX.w, vertical: 2.h),
                    decoration: BoxDecoration(
                      gradient: AppColours.brandGradient,
                      borderRadius: BorderRadius.circular(borderRadiusMax),
                    ),
                    child: Text('Main',
                        style: textStyleWhite(
                            tupleTextStyle: tupleExtraSmallSemiBold)),
                  ),
                ),
              if (isVerified)
                Positioned(
                  left: spacingXS,
                  top: spacingXS,
                  child: Container(
                    padding: EdgeInsets.all(2.r),
                    decoration: const BoxDecoration(
                        color: Colors.white, shape: BoxShape.circle),
                    child: Icon(Icons.verified,
                        size: 18.r, color: AppColours.superLikeColor),
                  ),
                ),
              if (!isVerified)
                Positioned(
                  right: spacingXS,
                  top: spacingXS,
                  child: GestureDetector(
                    onTap: () => onRemove(index),
                    child: Container(
                      padding: EdgeInsets.all(3.r),
                      decoration: const BoxDecoration(
                          color: Colors.white, shape: BoxShape.circle),
                      child: Icon(Icons.close,
                          size: 14.r, color: AppColours.primary),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
