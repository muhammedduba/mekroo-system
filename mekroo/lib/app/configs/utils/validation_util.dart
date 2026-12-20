import 'package:get/get.dart';
import 'package:mekroo/app/configs/constant/app_strings.dart';
import 'package:mekroo/app/core/controller/password_validation_state.dart';

class ValidationUtil {
  static String? requiredValidator(String? value) {
    if (value == null || value.isEmpty) {
      return AppStrings.badRequest.tr;
    }
    return null;
  }

  static bool isValidName(String name) {
    final trimmedName = name.trim();
    if (trimmedName.length < 2) return false;
    final nameRegex = RegExp(
      r'^[a-zA-Z\u0600-\u06FF]+(?:\s[a-zA-Z\u0600-\u06FF]+)*$',
    );
    return nameRegex.hasMatch(trimmedName);
  }

  static bool isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    return emailRegex.hasMatch(email);
  }

  static String? validatePassword(String password) {
    if (password.length < 8 || password.length > 12) {
      return AppStrings.passwordLength.tr;
    }
    if (!password.contains(RegExp(r'[A-Z]'))) {
      return AppStrings.passwordUppercase.tr;
    }
    if (!password.contains(RegExp(r'[a-z]'))) {
      return AppStrings.passwordLowercase.tr;
    }
    if (!password.contains(RegExp(r'[0-9]'))) {
      return AppStrings.passwordNumber.tr;
    }
    final hasSpecialChar = password.contains(RegExp(r'[^a-zA-Z0-9]'));
    if (!hasSpecialChar) {
      return AppStrings.passwordSpecialChar.tr;
    }
    return null;
  }

  static PasswordValidationState getPasswordValidationState(String password) {
    return PasswordValidationState(
      hasMinLength: password.length >= 8,
      hasMaxLength: password.length <= 12,
      hasUppercase: password.contains(RegExp(r'[A-Z]')),
      hasLowercase: password.contains(RegExp(r'[a-z]')),
      hasNumber: password.contains(RegExp(r'[0-9]')),
      hasSpecialChar: password.contains(RegExp(r'[^a-zA-Z0-9]')),
    );
  }
}
