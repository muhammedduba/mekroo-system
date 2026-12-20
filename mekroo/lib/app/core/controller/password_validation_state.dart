import 'package:equatable/equatable.dart';

class PasswordValidationState extends Equatable {
  final bool hasMinLength;
  final bool hasMaxLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasNumber;
  final bool hasSpecialChar;

  const PasswordValidationState({
    required this.hasMinLength,
    required this.hasMaxLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasNumber,
    required this.hasSpecialChar,
  });

  bool get isValid =>
      hasMinLength &&
      hasMaxLength &&
      hasUppercase &&
      hasLowercase &&
      hasNumber &&
      hasSpecialChar;

  @override
  List<Object?> get props => [
        hasMinLength,
        hasMaxLength,
        hasUppercase,
        hasLowercase,
        hasNumber,
        hasSpecialChar,
      ];
}
