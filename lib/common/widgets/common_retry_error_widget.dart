import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:love_loop/common/widgets/no_data_found_widget.dart';
import 'package:love_loop/constants/string_constants.dart';

class CommonRetryErrorWidget extends StatelessWidget {
  const CommonRetryErrorWidget({super.key, required this.onRetry, this.message});

  final VoidCallback onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return NoDataFoundWidget(
      icon: Icons.wifi_off_rounded,
      title: message ?? StringConstants.somethingWentWrong.tr(),
      buttonText: StringConstants.retry.tr(),
      onButtonTap: onRetry,
    );
  }
}
