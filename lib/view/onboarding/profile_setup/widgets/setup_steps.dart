import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/custom_chip.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/repository/mock/mock_backend.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view/common/widgets/photo_grid_editor.dart';
import 'package:love_loop/view/common/widgets/photo_verification_card.dart';
import 'package:love_loop/view_models/profile_setup_provider.dart';
import 'package:provider/provider.dart';

/// shared layout for every onboarding page
class _StepLayout extends StatelessWidget {
  const _StepLayout({required this.title, this.subtitle, required this.child});

  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(
          horizontal: spacingXL.w, vertical: spacingLG.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: textStyleHeading(tupleTextStyle: tupleHeading3)),
          if (subtitle != null) ...[
            SizedBox(height: spacingSM.h),
            Text(subtitle!, style: textStyleLight(tupleTextStyle: tuplePRegular)),
          ],
          SizedBox(height: spacing2XL.h),
          child,
        ],
      ),
    );
  }
}

class NameStep extends StatelessWidget {
  const NameStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ProfileSetupProvider>();
    return _StepLayout(
      title: StringConstants.myFirstNameIs.tr(),
      subtitle: StringConstants.nameHint.tr(),
      child: TextField(
        controller: provider.nameController,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        onChanged: (_) => provider.refresh(),
        style: textStyleDark(tupleTextStyle: tupleHeading5),
        cursorColor: AppColours.primary,
        decoration: InputDecoration(
          hintText: StringConstants.firstName.tr(),
          hintStyle: textStylePlaceHolder(tupleTextStyle: tupleHeading5),
          enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: AppColours.borderLightColor)),
          focusedBorder: const UnderlineInputBorder(
              borderSide:
                  BorderSide(color: AppColours.primary, width: 2)),
        ),
      ),
    );
  }
}

class BirthdayStep extends StatelessWidget {
  const BirthdayStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileSetupProvider>();
    final dob = provider.dateOfBirth;
    return _StepLayout(
      title: StringConstants.myBirthdayIs.tr(),
      subtitle: StringConstants.birthdayHint.tr(),
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadiusMd),
        onTap: () async {
          final now = DateTime.now();
          final picked = await showDatePicker(
            context: context,
            initialDate: dob ?? DateTime(now.year - 24, now.month, now.day),
            firstDate: DateTime(now.year - maxAge),
            lastDate: now,
          );
          if (picked != null) provider.setDob(picked);
        },
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
              horizontal: spacingLG.w, vertical: spacingLG.h),
          decoration: BoxDecoration(
            color: AppColours.bgBodyColor,
            borderRadius: BorderRadius.circular(borderRadiusMd),
          ),
          child: Row(
            children: [
              const Icon(Icons.cake_outlined, color: AppColours.primary),
              SizedBox(width: spacingMD.w),
              Text(
                dob == null
                    ? StringConstants.selectDate.tr()
                    : DateFormat('dd MMMM yyyy').format(dob),
                style: dob == null
                    ? textStylePlaceHolder(tupleTextStyle: tupleLargeMedium)
                    : textStyleDark(tupleTextStyle: tupleLargeMedium),
              ),
              const Spacer(),
              if (dob != null)
                Text('${calculateAge(dob)}',
                    style: textStylePrimary(tupleTextStyle: tupleHeading5)),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionTile extends StatelessWidget {
  const _OptionTile(
      {required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: spacingMD.h),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: double.infinity,
          height: commonButtonHeight.h,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadiusMax),
            border: Border.all(
                color: selected
                    ? AppColours.primary
                    : AppColours.borderLightColor,
                width: selected ? 2 : 1),
            color: selected
                ? AppColours.primarySubtle
                : AppColours.colorWhite,
          ),
          child: Text(label,
              style: selected
                  ? textStylePrimary(tupleTextStyle: tupleButtonText)
                  : textStyleLabel(tupleTextStyle: tupleButtonText)),
        ),
      ),
    );
  }
}

class GenderStep extends StatelessWidget {
  const GenderStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileSetupProvider>();
    return _StepLayout(
      title: StringConstants.iAmA.tr(),
      child: Column(
        children: Gender.values
            .map((g) => _OptionTile(
                  label: g.labelKey.tr(),
                  selected: provider.gender == g,
                  onTap: () => provider.setGender(g),
                ))
            .toList(),
      ),
    );
  }
}

class ShowMeStep extends StatelessWidget {
  const ShowMeStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileSetupProvider>();
    return _StepLayout(
      title: StringConstants.showMeTitle.tr(),
      child: Column(
        children: ShowMe.values
            .map((s) => _OptionTile(
                  label: s.labelKey.tr(),
                  selected: provider.showMe == s,
                  onTap: () => provider.setShowMe(s),
                ))
            .toList(),
      ),
    );
  }
}

class PhotosStep extends StatelessWidget {
  const PhotosStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileSetupProvider>();
    return _StepLayout(
      title: StringConstants.addPhotos.tr(),
      subtitle: StringConstants.addPhotosHint.tr(),
      child: Column(
        children: [
          PhotoGridEditor(
            photos: provider.photos,
            verifiedPhoto: provider.verifiedPhoto,
            onPick: provider.pickPhoto,
            onRemove: provider.removePhoto,
            onSample: provider.addSamplePhoto,
            onMakeMain: (i) => provider.reorderPhoto(i, 0),
          ),
          PhotoVerificationCard(
            isVerified: provider.hasVerifiedPhoto,
            isVerifying: provider.isVerifying,
            onTakeSelfie: provider.takeVerificationSelfie,
          ),
        ],
      ),
    );
  }
}

class InterestsStep extends StatelessWidget {
  const InterestsStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProfileSetupProvider>();
    return _StepLayout(
      title: StringConstants.interests.tr(),
      subtitle:
          '${StringConstants.interestsHint.tr()}  (${provider.interests.length}/$maxInterests)',
      child: Wrap(
        spacing: spacingSM.w,
        runSpacing: spacingSM.h,
        children: MockBackend.allInterests
            .map((i) => CustomChip(
                  label: i,
                  isSelected: provider.interests.contains(i),
                  onTap: () => provider.toggleInterest(i),
                ))
            .toList(),
      ),
    );
  }
}

class BioStep extends StatelessWidget {
  const BioStep({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<ProfileSetupProvider>();
    return _StepLayout(
      title: StringConstants.aboutMe.tr(),
      child: TextField(
        controller: provider.bioController,
        maxLines: 6,
        maxLength: maxBioLength,
        style: textStyleDark(tupleTextStyle: tuplePRegular),
        cursorColor: AppColours.primary,
        decoration: InputDecoration(
          hintText: StringConstants.bioHint.tr(),
          hintStyle: textStylePlaceHolder(tupleTextStyle: tuplePRegular),
          filled: true,
          fillColor: AppColours.bgBodyColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(borderRadiusMd),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}
