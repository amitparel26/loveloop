import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:love_loop/common/widgets/brand_logo.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/config/text_style_constant.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/view_models/init_provider.dart';
import 'package:provider/provider.dart';

/// Splash screen
class InitView extends StatefulWidget {
  const InitView({super.key});

  @override
  State<InitView> createState() => _InitViewState();
}

class _InitViewState extends State<InitView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<InitProvider>().actionOnInit(context: context);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(gradient: AppColours.brandGradient),
        child: SafeArea(
          child: Column(
            children: [
              const Spacer(),
              const BrandLogo(size: 40, white: true),
              SizedBox(height: spacingMD.h),
              Text(StringConstants.appTagline.tr(),
                  style: textStyleWhite(tupleTextStyle: tuplePRegular)),
              const Spacer(),
              Padding(
                padding: EdgeInsets.only(bottom: spacing4XL.h),
                child: SizedBox(
                  width: 24.r,
                  height: 24.r,
                  child: const CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
