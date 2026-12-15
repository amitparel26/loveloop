import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:love_loop/config/my_routes.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/discovery_settings_model.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/service/profile/profile_service.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/photo_verification_mixin.dart';
import 'package:provider/provider.dart';

enum ProfileSetupStep { name, birthday, gender, showMe, photos, interests, bio }

/// Tinder-style one-question-per-page onboarding
class ProfileSetupProvider with ChangeNotifier, PhotoVerificationMixin {
  final PageController pageController = PageController();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController bioController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  int currentIndex = 0;
  bool isLoading = false;

  DateTime? dateOfBirth;
  Gender? gender;
  ShowMe? showMe;
  final List<String> photos = [];
  @override
  String? verifiedPhoto;
  final Set<String> interests = {};

  @override
  List<String> get verificationPhotos => photos;

  List<ProfileSetupStep> get steps => ProfileSetupStep.values;

  ProfileSetupStep get currentStep => steps[currentIndex];

  bool get isLastStep => currentIndex == steps.length - 1;

  double get progress => (currentIndex + 1) / steps.length;

  bool get canContinue {
    switch (currentStep) {
      case ProfileSetupStep.name:
        return nameController.text.trim().length >= 2;
      case ProfileSetupStep.birthday:
        return dateOfBirth != null && calculateAge(dateOfBirth) >= minAge;
      case ProfileSetupStep.gender:
        return gender != null;
      case ProfileSetupStep.showMe:
        return showMe != null;
      case ProfileSetupStep.photos:
        return hasRequiredPhotos;
      case ProfileSetupStep.interests:
        return true; // optional
      case ProfileSetupStep.bio:
        return true; // optional
    }
  }

  void refresh() => notifyListeners();

  void setDob(DateTime dob) {
    dateOfBirth = dob;
    if (calculateAge(dob) < minAge) {
      showCustomToast(toastMsg: StringConstants.mustBe18.tr(), isError: true);
    }
    notifyListeners();
  }

  void setGender(Gender value) {
    gender = value;
    notifyListeners();
  }

  void setShowMe(ShowMe value) {
    showMe = value;
    notifyListeners();
  }

  void toggleInterest(String interest) {
    if (interests.contains(interest)) {
      interests.remove(interest);
    } else if (interests.length < maxInterests) {
      interests.add(interest);
    }
    notifyListeners();
  }

  Future<void> pickPhoto(ImageSource source) async {
    if (photos.length >= maxProfilePhotos) return;
    try {
      final file = await _picker.pickImage(
          source: source, imageQuality: 80, maxWidth: 1200);
      if (file != null) {
        photos.add(file.path);
        notifyListeners();
      }
    } catch (e) {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
    }
  }

  /// Lets people try the app on simulators without a camera roll
  void addSamplePhoto() {
    if (photos.length >= maxProfilePhotos) return;
    photos.add(
        'https://picsum.photos/seed/me${DateTime.now().millisecondsSinceEpoch}/600/900');
    notifyListeners();
  }

  void removePhoto(int index) {
    if (photos[index] == verifiedPhoto) return; // replaced by a new selfie
    photos.removeAt(index);
    notifyListeners();
  }

  void reorderPhoto(int oldIndex, int newIndex) {
    final item = photos.removeAt(oldIndex);
    photos.insert(newIndex, item);
    notifyListeners();
  }

  void back() {
    if (currentIndex == 0) return;
    currentIndex--;
    pageController.animateToPage(currentIndex,
        duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    notifyListeners();
  }

  Future<void> next({required BuildContext context}) async {
    if (!canContinue) return;
    closeKeyboard(context: context);
    if (isLastStep) {
      await _finish(context: context);
      return;
    }
    currentIndex++;
    pageController.animateToPage(currentIndex,
        duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    notifyListeners();
  }

  Future<void> _finish({required BuildContext context}) async {
    isLoading = true;
    notifyListeners();

    final authProvider = context.read<AuthProvider>();
    final profile = UserProfileModel(
      id: authProvider.authModel?.id,
      name: nameController.text.trim(),
      dateOfBirth: dateOfBirth,
      gender: gender,
      showMe: showMe,
      photos: List.of(photos),
      verifiedPhoto: verifiedPhoto,
      interests: interests.toList(),
      bio: bioController.text.trim(),
    );

    final ok = await authProvider.updateMyProfile(profile);
    // discovery defaults follow the onboarding answer
    await ProfileApiService.profileServiceInstance
        .saveDiscoverySettings(DiscoverySettingsModel(showMe: showMe!));
    if (ok && authProvider.authModel != null) {
      await authProvider.updateAuthModel(
          authModel: authProvider.authModel!.copyWith(isOnboarded: true));
    }

    isLoading = false;
    notifyListeners();
    if (!context.mounted) return;
    if (ok) {
      _reset();
      NavigatorUtils.navigatorUtilsInstance
          .navigatorClearStack(context, MyRoutes.dashboardScreen);
    } else {
      showCustomToast(
          toastMsg: StringConstants.somethingWentWrong.tr(), isError: true);
    }
  }

  void _reset() {
    currentIndex = 0;
    nameController.clear();
    bioController.clear();
    dateOfBirth = null;
    gender = null;
    showMe = null;
    photos.clear();
    verifiedPhoto = null;
    interests.clear();
  }
}
