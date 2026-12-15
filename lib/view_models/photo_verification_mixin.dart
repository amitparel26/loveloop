import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/service/profile/profile_service.dart';
import 'package:love_loop/utils/custom_http_utils.dart';
import 'package:love_loop/utils/utils.dart';

/// The verification selfie, shared by onboarding and edit profile.
///
/// The selfie is taken with the front camera (never the gallery), the server
/// matches its face with the user's other photos (if any) and, when it
/// matches, it becomes one of the profile photos and is marked verified.
mixin PhotoVerificationMixin on ChangeNotifier {
  final ImagePicker _selfiePicker = ImagePicker();

  bool isVerifying = false;

  /// The photo list being edited (local paths and server URLs)
  List<String> get verificationPhotos;

  String? get verifiedPhoto;
  set verifiedPhoto(String? value);

  /// The verified selfie is still in the photo list
  bool get hasVerifiedPhoto =>
      verifiedPhoto != null && verificationPhotos.contains(verifiedPhoto);

  /// A profile needs at least the verified selfie
  bool get hasRequiredPhotos => hasVerifiedPhoto;

  Future<void> takeVerificationSelfie() async {
    if (isVerifying) return;
    final photos = verificationPhotos;
    final previous = hasVerifiedPhoto ? verifiedPhoto : null;

    if (previous == null && photos.length >= maxProfilePhotos) {
      showCustomToast(
          toastMsg: StringConstants.photoSlotsFull.tr(), isError: true);
      return;
    }

    String? selfiePath;
    try {
      final selfie = await _selfiePicker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        imageQuality: 85,
        maxWidth: 1200,
      );
      selfiePath = selfie?.path;
    } catch (_) {
      if (FlavorsConfig.isMock) {
        // the offline demo on a simulator, which has no camera
        selfiePath =
            'https://picsum.photos/seed/selfie${DateTime.now().millisecondsSinceEpoch}/600/900';
      } else {
        showCustomToast(
            toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
        return;
      }
    }
    if (selfiePath == null) return;

    isVerifying = true;
    notifyListeners();
    try {
      final service = ProfileApiService.profileServiceInstance;
      // the server compares the selfie with photos it already has
      await service.uploadPending(photos);
      final url = await service.verifyPhoto(selfiePath);
      if (previous != null) photos.remove(previous);
      photos.add(url);
      verifiedPhoto = url;
      showCustomToast(toastMsg: StringConstants.photoVerified.tr());
    } on ApiException catch (e) {
      final message = e is FetchDataException ? null : e.message;
      showCustomToast(
          toastMsg:
              (message == null || message.isEmpty || message.startsWith('{'))
                  ? StringConstants.verificationFailed.tr()
                  : message,
          isError: true);
    } catch (_) {
      showCustomToast(
          toastMsg: StringConstants.verificationFailed.tr(), isError: true);
    } finally {
      isVerifying = false;
      notifyListeners();
    }
  }
}
