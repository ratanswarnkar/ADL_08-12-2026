class AppValidations {
  const AppValidations._();

  static String? validatePhoneNumber(String value, [int? expectedLength]) {
    final digitsOnly = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.isEmpty) {
      return 'Please enter your WhatsApp number';
    }

    // If expected length is provided, validate against it
    if (expectedLength != null) {
      if (digitsOnly.length != expectedLength) {
        return 'Number must be $expectedLength digits';
      }
    } else {
      // Fallback validation if no length specified
      if (digitsOnly.length < 6) {
        return 'Number must be at least 6 digits';
      }
    }

    return null;
  }

  static String? validateEmail(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter agency email';
    }
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(trimmed)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  /// WhatsApp / agency contact — digits only, typical mobile length.
  static String? validateAgencyContactPhone(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Please enter WhatsApp number';
    }
    final digitsOnly = trimmed.replaceAll(RegExp(r'[^0-9]'), '');
    if (digitsOnly.length < 10 || digitsOnly.length > 15) {
      return 'Enter a valid phone number (10–15 digits)';
    }
    return null;
  }

  static String? validateOtp(String value) {
    if (value.trim().length != 4) {
      return 'Enter the 4-digit code';
    }
    return null;
  }

  static String? validateUpiId(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter your UPI ID';
    final upiRegex = RegExp(r'^[a-zA-Z0-9.\-_]{2,256}@[a-zA-Z]{2,64}$');
    if (!upiRegex.hasMatch(trimmed)) return 'Enter a valid UPI ID (e.g. name@upi)';
    return null;
  }

  static String? validateAccountHolderName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter account holder name';
    if (trimmed.length < 2) return 'Name must be at least 2 characters';
    return null;
  }

  static String? validateAccountNumber(String? value) {
    final digits = value?.replaceAll(RegExp(r'\s'), '') ?? '';
    if (digits.isEmpty) return 'Please enter account number';
    if (!RegExp(r'^\d{9,18}$').hasMatch(digits)) {
      return 'Account number must be 9–18 digits';
    }
    return null;
  }

  static String? validateIfscCode(String? value) {
    final trimmed = value?.trim().toUpperCase() ?? '';
    if (trimmed.isEmpty) return 'Please enter IFSC code';
    if (!RegExp(r'^[A-Z]{4}0[A-Z0-9]{6}$').hasMatch(trimmed)) {
      return 'Enter a valid IFSC code (e.g. SBIN0001234)';
    }
    return null;
  }

  static String? validateBankName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter bank name';
    if (trimmed.length < 2) return 'Bank name must be at least 2 characters';
    return null;
  }

  static String? validateBranchName(String? value) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter branch name';
    if (trimmed.length < 2) return 'Branch name must be at least 2 characters';
    return null;
  }

  static String? validateWithdrawalDollarAmount(
    String? value,
    double maxDollars,
  ) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter amount';
    final amount = double.tryParse(trimmed);
    if (amount == null || amount <= 0) return 'Enter a valid amount';
    if (amount > maxDollars) {
      return 'Amount cannot exceed \$${maxDollars.toStringAsFixed(2)}';
    }
    return null;
  }

  static String? validateWithdrawalAmount(String? value, int maxAmount) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) return 'Please enter amount';
    final amount = int.tryParse(trimmed);
    if (amount == null || amount < 1) return 'Enter a valid amount';
    if (amount > maxAmount) return 'Amount cannot exceed $maxAmount beans';
    return null;
  }
}

