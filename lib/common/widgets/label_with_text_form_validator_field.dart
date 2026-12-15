import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';

/// Label + FormBuilderTextField, same idea as globall_app's widget
class LabelWithTextFormValidatorField extends StatelessWidget {
  const LabelWithTextFormValidatorField({
    super.key,
    required this.name,
    this.label,
    this.fieldController,
    this.hintText,
    this.maxLines = 1,
    this.maxLength,
    this.obscureText = false,
    this.onEyeIconTap,
    this.validator,
    this.onChanged,
    this.inputType,
    this.autofillHints,
    this.inputFormatters,
    this.prefixIcon,
    this.textInputAction,
    this.initialValue,
  });

  final String name;
  final String? label;
  final TextEditingController? fieldController;
  final String? hintText;
  final int maxLines;
  final int? maxLength;

  /// when [onEyeIconTap] is set the field is treated as a password field
  final bool obscureText;
  final VoidCallback? onEyeIconTap;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String?>? onChanged;
  final TextInputType? inputType;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final IconData? prefixIcon;
  final TextInputAction? textInputAction;
  final String? initialValue;

  OutlineInputBorder _border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(borderRadiusMd),
        borderSide: BorderSide(color: color),
      );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: spacingLG.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) ...[
            Text(label!, style: textStyleLabel(tupleTextStyle: tupleLabel)),
            SizedBox(height: spacingSM.h),
          ],
          FormBuilderTextField(
            name: name,
            controller: fieldController,
            initialValue: fieldController == null ? initialValue : null,
            maxLines: maxLines,
            maxLength: maxLength,
            obscureText: obscureText,
            validator: validator,
            onChanged: onChanged,
            keyboardType: inputType,
            autofillHints: autofillHints,
            inputFormatters: inputFormatters,
            textInputAction: textInputAction,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: textStyleDark(tupleTextStyle: tupleInputText),
            cursorColor: AppColours.primary,
            decoration: InputDecoration(
              hintText: hintText,
              hintStyle: textStylePlaceHolder(tupleTextStyle: tupleInputText),
              filled: true,
              fillColor: AppColours.bgBodyColor,
              contentPadding: EdgeInsets.symmetric(
                  horizontal: spacingLG.w, vertical: spacingMD.h),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: AppColours.textLightColor)
                  : null,
              suffixIcon: onEyeIconTap != null
                  ? IconButton(
                      onPressed: onEyeIconTap,
                      icon: Icon(
                        obscureText ? Icons.visibility_off : Icons.visibility,
                        color: AppColours.textLightColor,
                      ),
                    )
                  : null,
              border: _border(AppColours.borderSubtleLightColor),
              enabledBorder: _border(AppColours.borderSubtleLightColor),
              focusedBorder: _border(AppColours.primary),
              errorBorder: _border(AppColours.textDangerColor),
              focusedErrorBorder: _border(AppColours.textDangerColor),
            ),
          ),
        ],
      ),
    );
  }
}
