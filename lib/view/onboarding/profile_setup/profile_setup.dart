import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view/onboarding/profile_setup/widgets/setup_steps.dart';
import 'package:love_loop/view_models/profile_setup_provider.dart';
import 'package:provider/provider.dart';

class ProfileSetupView extends StatelessWidget {
  const ProfileSetupView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ProfileSetupProvider>(builder: (context, provider, _) {
      return PopScope(
        canPop: provider.currentIndex == 0,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) provider.back();
        },
        child: ModalProgressHUD(
          inAsyncCall: provider.isLoading,
          child: GestureDetector(
            onTap: () => closeKeyboard(context: context),
            child: Scaffold(
              body: SafeArea(
                child: ResponsiveCenter(
                  child: Column(
                    children: [
                      // header: back + progress
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: spacingSM.w, vertical: spacingSM.h),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: provider.currentIndex == 0
                                  ? null
                                  : provider.back,
                              icon: Icon(Icons.arrow_back_ios_new,
                                  color: provider.currentIndex == 0
                                      ? Colors.transparent
                                      : AppColours.textDarkColor),
                            ),
                            Expanded(
                              child: ClipRRect(
                                borderRadius:
                                    BorderRadius.circular(borderRadiusMax),
                                child: LinearProgressIndicator(
                                  value: provider.progress,
                                  minHeight: progressStepHeight,
                                  color: AppColours.primary,
                                  backgroundColor:
                                      AppColours.borderSubtleLightColor,
                                ),
                              ),
                            ),
                            SizedBox(width: spacingLG.w),
                            Text(
                              StringConstants.stepOf.tr(args: [
                                '${provider.currentIndex + 1}',
                                '${provider.steps.length}'
                              ]),
                              style: textStyleLight(tupleTextStyle: tupleSmall),
                            ),
                            SizedBox(width: spacingLG.w),
                          ],
                        ),
                      ),
                      Expanded(
                        child: PageView(
                          controller: provider.pageController,
                          physics: const NeverScrollableScrollPhysics(),
                          children: const [
                            NameStep(),
                            BirthdayStep(),
                            GenderStep(),
                            ShowMeStep(),
                            PhotosStep(),
                            InterestsStep(),
                            BioStep(),
                          ],
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                            spacingXL.w, spacingSM.h, spacingXL.w, spacingLG.h),
                        child: PrimaryButton(
                          title: provider.isLastStep
                              ? StringConstants.letsGo.tr()
                              : StringConstants.continueText.tr(),
                          isDisabled: !provider.canContinue,
                          onPressed: () => provider.next(context: context),
                        ),
                      ),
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
