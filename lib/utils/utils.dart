import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:love_loop/config/styles.dart';
import 'package:love_loop/constants/enum_constants.dart';
import 'package:love_loop/constants/subscription_constants.dart';
import 'package:love_loop/my_models/auth_response_model.dart';
import 'package:love_loop/utils/shared_prefs_utils.dart';

/// Common helpers shared across the app (same role as globall_app/utils.dart)

void showCustomToast({required String toastMsg, bool isError = false}) {
  Fluttertoast.cancel();
  Fluttertoast.showToast(
    msg: toastMsg,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    backgroundColor:
        isError ? AppColours.textDangerColor : AppColours.textDarkColor,
    textColor: Colors.white,
    fontSize: 14,
  );
}

void closeKeyboard({required BuildContext context}) {
  FocusScope.of(context).unfocus();
}

Future<bool> saveAuthModelToSharedPref(AuthModel authModel) async {
  return SharedPrefUtils.sharedPrefUtilsInstance
      .saveObject(authModel, SharedPrefEnum.authModel.value);
}

Future<AuthModel> getAuthModelFromSharedPref() async {
  final data = await SharedPrefUtils.sharedPrefUtilsInstance
      .getObject(SharedPrefEnum.authModel.value);
  if (data is Map<String, dynamic>) return AuthModel.fromJson(data);
  return AuthModel();
}

/// "₹50"
String formatPrice(int amount) => '${SubscriptionRules.currencySymbol}$amount';

int calculateAge(DateTime? dob) {
  if (dob == null) return 0;
  final now = DateTime.now();
  int age = now.year - dob.year;
  if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
    age--;
  }
  return age;
}

String todayKey() {
  final now = DateTime.now();
  return '${now.year}-${now.month}-${now.day}';
}
