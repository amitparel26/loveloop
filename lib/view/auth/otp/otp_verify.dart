import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/async_call_parent_widget.dart';
import 'package:love_loop/common/widgets/buttons/primary_button.dart';
import 'package:love_loop/config/flavors/flavors_config.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/service/auth/auth_service.dart';
import 'package:love_loop/utils/responsive_utils.dart';
import 'package:love_loop/utils/utils.dart';
import 'package:love_loop/view_models/phone_auth_provider.dart';
import 'package:provider/provider.dart';

/// Step 2: type (or autofill) the 6-digit code from the SMS.
class OtpVerifyView extends StatelessWidget {
  const OtpVerifyView({super.key});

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
                      SizedBox(height: spacing2XL.h),
                      Text(StringConstants.otpTitle.tr(),
                          textAlign: TextAlign.center,
                          style:
                              textStyleHeading(tupleTextStyle: tupleHeading3)),
                      SizedBox(height: spacingMD.h),
                      Text(
                          StringConstants.otpSubtitle
                              .tr(args: [provider.sentTo]),
                          textAlign: TextAlign.center,
                          style: textStyleParagraph(
                              tupleTextStyle: tuplePRegular)),
                      TextButton(
                        onPressed: () =>
                            provider.changeNumber(context: context),
                        child: Text(StringConstants.changeNumber.tr(),
                            style: textStylePrimary(
                                tupleTextStyle: tupleSmallMedium)),
                      ),
                      SizedBox(height: spacingXL.h),
                      _OtpBoxes(
                        controller: provider.otpController,
                        length: PhoneAuthProvider.otpLength,
                        onChanged: () =>
                            provider.onOtpChanged(context: context),
                      ),
                      if (FlavorsConfig.isMock) ...[
                        SizedBox(height: spacingMD.h),
                        Text(
                            StringConstants.demoOtpHint
                                .tr(args: [AuthApiService.mockOtp]),
                            textAlign: TextAlign.center,
                            style: textStyleParagraph(
                                tupleTextStyle: tupleSmall)),
                      ],
                      SizedBox(height: spacing3XL.h),
                      PrimaryButton(
                        title: StringConstants.verify.tr(),
                        isDisabled: !provider.isOtpComplete,
                        onPressed: () => provider.verifyCode(context: context),
                      ),
                      SizedBox(height: spacingLG.h),
                      Center(
                        child: provider.resendIn > 0
                            ? Text(
                                StringConstants.resendIn.tr(
                                    args: [provider.resendIn.toString()]),
                                style: textStyleParagraph(
                                    tupleTextStyle: tupleSmall))
                            : TextButton(
                                onPressed: provider.resendCode,
                                child: Text(StringConstants.resendCode.tr(),
                                    style: textStylePrimary(
                                        tupleTextStyle: tupleSmallMedium)),
                              ),
                      ),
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

/// Six boxes over one hidden text field, so paste and SMS autofill
/// (iOS "From Messages", Android one-time-code) fill every box at once.
class _OtpBoxes extends StatefulWidget {
  const _OtpBoxes(
      {required this.controller, required this.length, required this.onChanged});

  final TextEditingController controller;
  final int length;
  final VoidCallback onChanged;

  @override
  State<_OtpBoxes> createState() => _OtpBoxesState();
}

class _OtpBoxesState extends State<_OtpBoxes> {
  final FocusNode _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _focus.requestFocus());
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final code = widget.controller.text;
    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Stack(
        children: [
          // the real input, invisible
          Opacity(
            opacity: 0,
            child: SizedBox(
              height: 56.h,
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(widget.length),
                ],
                showCursor: false,
                enableInteractiveSelection: false,
                onChanged: (_) {
                  setState(() {});
                  widget.onChanged();
                },
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(widget.length, (i) {
              final filled = i < code.length;
              final active = _focus.hasFocus &&
                  (i == code.length ||
                      (code.length == widget.length && i == widget.length - 1));
              return Container(
                width: 46.w,
                height: 56.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColours.bgBodyColor,
                  borderRadius: BorderRadius.circular(borderRadiusMd),
                  border: Border.all(
                    color: active
                        ? AppColours.primary
                        : AppColours.borderSubtleLightColor,
                    width: active ? 1.6 : 1,
                  ),
                ),
                child: Text(filled ? code[i] : '',
                    style: textStyleHeading(tupleTextStyle: tupleHeading5)),
              );
            }),
          ),
        ],
      ),
    );
  }
}
