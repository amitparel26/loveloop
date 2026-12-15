import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/common_app_bar.dart';
import 'package:love_loop/common/widgets/custom_chip.dart';
import 'package:love_loop/common/widgets/label_with_text_form_validator_field.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view/common/widgets/photo_grid_editor.dart';
import 'package:love_loop/view/common/widgets/photo_verification_card.dart';
import 'package:love_loop/view_models/auth_provider.dart';
import 'package:love_loop/view_models/edit_profile_provider.dart';
import 'package:provider/provider.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  @override
  void initState() {
    super.initState();
    context
        .read<EditProfileProvider>()
        .init(context.read<AuthProvider>().myProfile);
  }

  Widget _section(String title) => Padding(
        padding: EdgeInsets.only(top: spacing2XL.h, bottom: spacingMD.h),
        child: Text(title,
            style: textStyleHeading(tupleTextStyle: tupleLargeSemiBold)),
      );

  @override
  Widget build(BuildContext context) {
    return Consumer<EditProfileProvider>(builder: (context, provider, _) {
      final draft = provider.draft;
      return ModalProgressHUD(
        inAsyncCall: provider.isSaving,
        child: GestureDetector(
          onTap: () => closeKeyboard(context: context),
          child: Scaffold(
            appBar: CommonAppBar(
              title: StringConstants.editProfile.tr(),
              actions: [
                TextButton(
                  onPressed: () => provider.save(context: context),
                  child: Text(StringConstants.save.tr(),
                      style: textStylePrimary(tupleTextStyle: tuplePSemiBold)),
                ),
              ],
            ),
            body: SafeArea(
              child: ResponsiveCenter(
                child: FormBuilder(
                  child: ListView(
                    padding: EdgeInsets.symmetric(horizontal: spacingXL.w),
                    children: [
                      _section(StringConstants.addPhotos.tr()),
                      PhotoGridEditor(
                        photos: draft.photos,
                        verifiedPhoto: draft.verifiedPhoto,
                        onPick: provider.pickPhoto,
                        onRemove: provider.removePhoto,
                        onSample: provider.addSamplePhoto,
                        onMakeMain: provider.makeMainPhoto,
                      ),
                      PhotoVerificationCard(
                        isVerified: provider.hasVerifiedPhoto,
                        isVerifying: provider.isVerifying,
                        onTakeSelfie: provider.takeVerificationSelfie,
                      ),
                      _section(StringConstants.aboutMe.tr()),
                      LabelWithTextFormValidatorField(
                        name: 'bio',
                        fieldController: provider.bioController,
                        hintText: StringConstants.bioHint.tr(),
                        maxLines: 4,
                        maxLength: maxBioLength,
                      ),
                      _section(StringConstants.interests.tr()),
                      Wrap(
                        spacing: spacingSM.w,
                        runSpacing: spacingSM.h,
                        children: MockBackend.allInterests
                            .map((i) => CustomChip(
                                  label: i,
                                  isSelected: draft.interests.contains(i),
                                  onTap: () => provider.toggleInterest(i),
                                ))
                            .toList(),
                      ),
                      SizedBox(height: spacingLG.h),
                      LabelWithTextFormValidatorField(
                        name: 'job',
                        label: StringConstants.jobTitle.tr(),
                        fieldController: provider.jobController,
                        prefixIcon: Icons.work_outline,
                      ),
                      LabelWithTextFormValidatorField(
                        name: 'company',
                        label: StringConstants.company.tr(),
                        fieldController: provider.companyController,
                        prefixIcon: Icons.business_outlined,
                      ),
                      LabelWithTextFormValidatorField(
                        name: 'school',
                        label: StringConstants.school.tr(),
                        fieldController: provider.schoolController,
                        prefixIcon: Icons.school_outlined,
                      ),
                      LabelWithTextFormValidatorField(
                        name: 'city',
                        label: StringConstants.city.tr(),
                        fieldController: provider.cityController,
                        prefixIcon: Icons.home_outlined,
                      ),
                      _section(StringConstants.iAmA.tr()),
                      Wrap(
                        spacing: spacingSM.w,
                        children: Gender.values
                            .map((g) => CustomChip(
                                  label: g.labelKey.tr(),
                                  isSelected: draft.gender == g,
                                  onTap: () => provider.setGender(g),
                                ))
                            .toList(),
                      ),
                      SizedBox(height: spacing4XL.h),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }
}
