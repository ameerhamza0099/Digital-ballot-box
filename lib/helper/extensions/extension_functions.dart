
import '../resources/string_resources.dart';

extension ValidationExtensions on String {
  bool isValidEmail() {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(this);
  }

  bool isValidPassword() {
    return RegExp(r'^(?=.*[A-Za-z])(?=.*\d)[A-Za-z\d@$!%*#?&]{6,}$')
        .hasMatch(this);
  }

  String? validateValue() {
    if (this.isEmpty) {
      return StringResources.STR_VALUE_VALIDATION;
    }
    return null;
  }

  String? validateEmail() {
    if (this.isEmpty) {
      return StringResources.STR_EMPTY_EMAIL_VALIDATION;
    }
    if (!this.isValidEmail()) {
      return StringResources.STR_INCORRECT_EMAIL_FORMAT_VALIDATION;
    }
    return null;
  }

  String? validatePassword() {
    if (this.isEmpty) {
      return StringResources.STR_EMPTY_PASSWORD_VALIDATION;
    }

    if (this.length < 8) {
      return StringResources.STR_INCORRECT_PASSWORD_LENGTH_VALIDATION;
    }
    if (!this.isValidPassword()) {
      return StringResources.STR_INCORRECT_PASSWORD_FORMAT_VALIDATION;
    }
    return null;
  }

  String? validateCnic() {
    if (this.isEmpty) {
      return 'Please Enter CNIC';
    }

    if (this.length < 13 || this.length > 13) {
      return 'CNIC should be without dashes and exact 13 digits long';
    }
    return null;
  }
}


