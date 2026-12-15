import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/brand_logo.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/phone_auth_provider.dart';
import 'package:provider/provider.dart';

/// Step 1: enter the phone number. Used for both sign in and sign up.
class PhoneLoginView extends StatelessWidget {
  const PhoneLoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<PhoneAuthProvider>(builder: (context, provider, _) {
      return ModalProgressHUD(
        inAsyncCall: provider.isLoading,
        child: GestureDetector(
          onTap: () => closeKeyboard(context: context),
          child: Scaffold(
            appBar: AppBar(
              backgroundColor: AppColours.colorWhite,
              surfaceTintColor: AppColours.colorWhite,
              elevation: 0,
            ),
            body: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: spacingXL.w),
                child: ResponsiveCenter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: spacingXL.h),
                      const Center(child: BrandLogo(size: 30)),
                      SizedBox(height: spacing3XL.h),
                      Text(StringConstants.phoneTitle.tr(),
                          textAlign: TextAlign.center,
                          style:
                              textStyleHeading(tupleTextStyle: tupleHeading3)),
                      SizedBox(height: spacingMD.h),
                      Text(StringConstants.phoneSubtitle.tr(),
                          textAlign: TextAlign.center,
                          style: textStyleParagraph(
                              tupleTextStyle: tuplePRegular)),
                      SizedBox(height: spacing3XL.h),
                      Text(StringConstants.phoneNumber.tr(),
                          style: textStyleLabel(tupleTextStyle: tupleLabel)),
                      SizedBox(height: spacingSM.h),
                      AutofillGroup(
                        child: Row(
                          children: [
                            SizedBox(
                              width: 84.w,
                              child: _PhoneInput(
                                controller: provider.countryCodeController,
                                hint: '+91',
                                autofillHints: const [
                                  AutofillHints.telephoneNumberCountryCode
                                ],
                                formatters: [
                                  FilteringTextInputFormatter.allow(
                                      RegExp(r'[+\d]')),
                                  LengthLimitingTextInputFormatter(4),
                                ],
                                onChanged: provider.refresh,
                              ),
                            ),
                            SizedBox(width: spacingMD.w),
                            Expanded(
                              child: _PhoneInput(
                                controller: provider.phoneController,
                                hint: StringConstants.enterPhone.tr(),
                                autofocus: true,
                                autofillHints: const [
                                  AutofillHints.telephoneNumberNational
                                ],
                                formatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(14),
                                ],
                                onChanged: provider.refresh,
                                onSubmitted: () =>
                                    provider.sendCode(context: context),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: spacing3XL.h),
                      PrimaryButton(
                        title: StringConstants.sendCode.tr(),
                        isDisabled: !provider.isPhoneValid,
                        onPressed: () => provider.sendCode(context: context),
                      ),
                      SizedBox(height: spacingXL.h),
                      Text(StringConstants.termsText.tr(),
                          textAlign: TextAlign.center,
                          style:
                              textStyleParagraph(tupleTextStyle: tupleSmall)),
                      SizedBox(height: spacing2XL.h),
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

class _PhoneInput extends StatelessWidget {
  const _PhoneInput({
    required this.controller,
    required this.hint,
    required this.formatters,
    required this.onChanged,
    this.autofillHints,
    this.autofocus = false,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final List<TextInputFormatter> formatters;
  final VoidCallback onChanged;
  final Iterable<String>? autofillHints;
  final bool autofocus;
  final VoidCallback? onSubmitted;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusMd),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: TextInputType.phone,
      textInputAction: TextInputAction.done,
      autofillHints: autofillHints,
      inputFormatters: formatters,
      onChanged: (_) => onChanged(),
      onSubmitted: (_) => onSubmitted?.call(),
      style: textStyleDark(tupleTextStyle: tupleInputText),
      cursorColor: AppColours.primary,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: textStylePlaceHolder(tupleTextStyle: tupleInputText),
        filled: true,
        fillColor: AppColours.bgBodyColor,
        contentPadding: EdgeInsets.symmetric(
            horizontal: spacingLG.w, vertical: spacingMD.h),
        border: _border(AppColours.borderSubtleLightColor),
        enabledBorder: _border(AppColours.borderSubtleLightColor),
        focusedBorder: _border(AppColours.primary),
      ),
    );
  }
}
