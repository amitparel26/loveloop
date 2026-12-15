import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/my_models/user_profile_model.dart';
import 'package:love_loop/utils/navigator_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/photo_verification_mixin.dart';
import 'package:provider/provider.dart';

class EditProfileProvider with ChangeNotifier, PhotoVerificationMixin {
  final ImagePicker _picker = ImagePicker();

  final TextEditingController bioController = TextEditingController();
  final TextEditingController jobController = TextEditingController();
  final TextEditingController companyController = TextEditingController();
  final TextEditingController schoolController = TextEditingController();
  final TextEditingController cityController = TextEditingController();

  UserProfileModel draft = UserProfileModel();
  bool isSaving = false;

  @override
  List<String> get verificationPhotos => draft.photos;

  @override
  String? get verifiedPhoto => draft.verifiedPhoto;

  @override
  set verifiedPhoto(String? value) => draft.verifiedPhoto = value;

  void init(UserProfileModel? profile) {
    draft = profile?.copy() ?? UserProfileModel();
    bioController.text = draft.bio ?? '';
    jobController.text = draft.jobTitle ?? '';
    companyController.text = draft.company ?? '';
    schoolController.text = draft.school ?? '';
    cityController.text = draft.city ?? '';
  }

  void setGender(Gender g) {
    draft.gender = g;
    notifyListeners();
  }

  void toggleInterest(String interest) {
    if (draft.interests.contains(interest)) {
      draft.interests.remove(interest);
    } else if (draft.interests.length < maxInterests) {
      draft.interests.add(interest);
    }
    notifyListeners();
  }

  Future<void> pickPhoto(ImageSource source) async {
    if (draft.photos.length >= maxProfilePhotos) return;
    final file = await _picker.pickImage(
        source: source, imageQuality: 80, maxWidth: 1200);
    if (file != null) {
      draft.photos.add(file.path);
      notifyListeners();
    }
  }

  void addSamplePhoto() {
    if (draft.photos.length >= maxProfilePhotos) return;
    draft.photos.add(
        'https://picsum.photos/seed/me${DateTime.now().millisecondsSinceEpoch}/600/900');
    notifyListeners();
  }

  void removePhoto(int index) {
    if (draft.photos.length <= minProfilePhotos) return;
    if (draft.photos[index] == draft.verifiedPhoto) return; // retake instead
    draft.photos.removeAt(index);
    notifyListeners();
  }

  void makeMainPhoto(int index) {
    final p = draft.photos.removeAt(index);
    draft.photos.insert(0, p);
    notifyListeners();
  }

  Future<void> save({required BuildContext context}) async {
    closeKeyboard(context: context);
    if (!hasRequiredPhotos) {
      showCustomToast(
          toastMsg: StringConstants.photosRequired.tr(), isError: true);
      return;
    }
    draft.bio = bioController.text.trim();
    draft.jobTitle = jobController.text.trim();
    draft.company = companyController.text.trim();
    draft.school = schoolController.text.trim();
    draft.city = cityController.text.trim();

    isSaving = true;
    notifyListeners();
    final ok = await context.read<AuthProvider>().updateMyProfile(draft);
    isSaving = false;
    notifyListeners();

    showCustomToast(
        toastMsg: ok
            ? StringConstants.profileSaved.tr()
            : StringConstants.somethingWentWrong.tr(),
        isError: !ok);
    if (ok && context.mounted) {
      NavigatorUtils.navigatorUtilsInstance.navigatorPopScreen(context);
    }
  }
}
