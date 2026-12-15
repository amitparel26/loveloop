import 'package:easy_localization/easy_localization.dart';
import 'package:love_loop/constants/app_constants.dart';
import 'package:love_loop/constants/string_constants.dart';
import 'package:love_loop/utils/utils.dart';

class ValidationUtils {
  static final ValidationUtils _validationUtils = ValidationUtils();

  static ValidationUtils get validationUtilsInstance => _validationUtils;

  final RegExp _emailRegex =
      RegExp(r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+");

  String? validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return StringConstants.fieldRequired.tr();
    }
    if (!_emailRegex.hasMatch(value.trim())) {
      return StringConstants.invalidEmail.tr();
    }
    return null;
  }

  String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return StringConstants.fieldRequired.tr();
    }
    if (value.length < 8) return StringConstants.passwordTooShort.tr();
    return null;
  }

  String? validateConfirmPassword(String? value, String password) {
    final error = validatePassword(value);
    if (error != null) return error;
    if (value != password) return StringConstants.passwordMismatch.tr();
    return null;
  }

  String? validateRequired(String? value) {
    if (value == null || value.trim().isEmpty) {
      return StringConstants.fieldRequired.tr();
    }
    return null;
  }

  String? validateName(String? value) {
    final error = validateRequired(value);
    if (error != null) return error;
    if (value!.trim().length < 2) return StringConstants.nameTooShort.tr();
    return null;
  }

  String? validateDob(DateTime? dob) {
    if (dob == null) return StringConstants.fieldRequired.tr();
    if (calculateAge(dob) < minAge) return StringConstants.mustBe18.tr();
    return null;
  }
}
