class BankAccount {
  final int id;
  final int userId;
  final String accountType;
  final String? accountHolderName;
  final String? bankName;
  final String? accountNumber;
  final String? ifscCode;
  final String? branchName;
  final String? upiId;
  final bool isDefault;
  final int status;

  const BankAccount({
    required this.id,
    required this.userId,
    required this.accountType,
    this.accountHolderName,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.branchName,
    this.upiId,
    this.isDefault = false,
    this.status = 1,
  });

  bool get isUpi => accountType.toLowerCase() == 'upi';
  bool get isBank => accountType.toLowerCase() == 'bank';

  String get displayTitle {
    if (isUpi) return upiId ?? 'UPI Account';
    return accountHolderName ?? bankName ?? 'Bank Account';
  }

  String get displaySubtitle {
    if (isUpi) return 'UPI';
    final parts = <String>[
      if (bankName != null && bankName!.isNotEmpty) bankName!,
      if (accountNumber != null && accountNumber!.isNotEmpty)
        _maskAccountNumber(accountNumber!),
      if (ifscCode != null && ifscCode!.isNotEmpty) ifscCode!,
    ];
    return parts.join(' • ');
  }

  static String _maskAccountNumber(String number) {
    if (number.length <= 4) return number;
    return '****${number.substring(number.length - 4)}';
  }

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      accountType: json['account_type'] as String? ?? 'bank',
      accountHolderName: json['account_holder_name'] as String?,
      bankName: json['bank_name'] as String?,
      accountNumber: json['account_number'] as String?,
      ifscCode: json['ifsc_code'] as String?,
      branchName: json['branch_name'] as String?,
      upiId: json['upi_id'] as String?,
      isDefault: json['is_default'] == 1 || json['is_default'] == true,
      status: _int(json['status'], fallback: 1),
    );
  }

  static int _int(dynamic value, {int fallback = 0}) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }
}

class AddBankAccountRequest {
  final int userId;
  final String accountType;
  final String? accountHolderName;
  final String? bankName;
  final String? accountNumber;
  final String? ifscCode;
  final String? branchName;
  final String? upiId;

  const AddBankAccountRequest({
    required this.userId,
    required this.accountType,
    this.accountHolderName,
    this.bankName,
    this.accountNumber,
    this.ifscCode,
    this.branchName,
    this.upiId,
  });

  Map<String, dynamic> toJson() {
    final data = <String, dynamic>{
      'user_id': userId,
      'account_type': accountType,
    };
    if (accountType == 'upi') {
      data['upi_id'] = upiId;
    } else {
      data['account_holder_name'] = accountHolderName;
      data['bank_name'] = bankName;
      data['account_number'] = accountNumber;
      data['ifsc_code'] = ifscCode;
      data['branch_name'] = branchName;
    }
    return data;
  }
}
