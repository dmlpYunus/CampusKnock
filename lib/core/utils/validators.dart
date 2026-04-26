import 'package:email_validator/email_validator.dart';
import '../constants/app_constants.dart';

class AppValidators {
  static String? email(String? value) {
    if (value == null || value.isEmpty) return 'Email boş bırakılamaz';
    if (!EmailValidator.validate(value)) return 'Geçerli bir email girin';
    return null;
  }

  /// Returns a localized email validator function.
  static String? Function(String?) emailValidator(String locale) {
    final isTr = locale == 'tr';
    return (value) {
      if (value == null || value.isEmpty) {
        return isTr ? 'Email boş bırakılamaz' : 'Email cannot be empty';
      }
      if (!EmailValidator.validate(value)) {
        return isTr ? 'Geçerli bir email girin' : 'Enter a valid email address';
      }
      return null;
    };
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) return 'Şifre boş bırakılamaz';
    if (value.length < AppConstants.minPasswordLength) {
      return 'Şifre en az ${AppConstants.minPasswordLength} karakter olmalı';
    }
    if (value == value.toLowerCase()) return 'Şifre en az 1 büyük harf içermeli';
    if (!value.contains(RegExp('[0-9]'))) return 'Şifre en az 1 rakam içermeli';
    return null;
  }

  static String? passwordLocalized(String? value, String locale) {
    final isTr = locale == 'tr';
    if (value == null || value.isEmpty) {
      return isTr ? 'Şifre boş bırakılamaz' : 'Password cannot be empty';
    }
    if (value.length < AppConstants.minPasswordLength) {
      return isTr
          ? 'Şifre en az ${AppConstants.minPasswordLength} karakter olmalı'
          : 'Password must be at least ${AppConstants.minPasswordLength} characters';
    }
    if (value == value.toLowerCase()) {
      return isTr
          ? 'Şifre en az 1 büyük harf içermeli'
          : 'Password must contain at least 1 uppercase letter';
    }
    if (!value.contains(RegExp('[0-9]'))) {
      return isTr
          ? 'Şifre en az 1 rakam içermeli'
          : 'Password must contain at least 1 number';
    }
    return null;
  }

  static String? confirmPassword(String? value, String? original,
      {String locale = 'tr'}) {
    final isTr = locale == 'tr';
    if (value == null || value.isEmpty) {
      return isTr
          ? 'Şifre tekrarı boş bırakılamaz'
          : 'Please confirm your password';
    }
    if (value != original) {
      return isTr ? 'Şifreler eşleşmiyor' : 'Passwords do not match';
    }
    return null;
  }

  static String? required(String? value,
      {String? label, String locale = 'tr'}) {
    if (value == null || value.trim().isEmpty) {
      final isTr = locale == 'tr';
      return isTr
          ? '${label ?? 'Bu alan'} boş bırakılamaz'
          : '${label ?? 'This field'} cannot be empty';
    }
    return null;
  }

  static String? studentNumber(String? value) {
    if (value == null || value.trim().isEmpty) return 'Öğrenci numarası boş bırakılamaz';
    return null;
  }

  static String? studentNumberLocalized(String? value, String locale) {
    if (value == null || value.trim().isEmpty) {
      return locale == 'tr'
          ? 'Öğrenci numarası boş bırakılamaz'
          : 'Student number cannot be empty';
    }
    return null;
  }

  static String requiredMessage(String locale) {
    return locale == 'tr' ? 'Bu alan boş bırakılamaz' : 'This field cannot be empty';
  }
}
