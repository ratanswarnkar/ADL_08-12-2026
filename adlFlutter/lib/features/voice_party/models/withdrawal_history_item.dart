class WithdrawalHistoryItem {
  final int id;
  final int userId;
  final int bankAccountId;
  final int superbeans;
  final String dollarAmount;
  final String paymentMethod;
  final String status;
  final String? remarks;
  final String? transactionId;
  final DateTime? requestedAt;
  final DateTime? processedAt;
  final String? accountHolderName;
  final String? bankName;
  final String? accountNumber;
  final String? upiId;

  const WithdrawalHistoryItem({
    required this.id,
    required this.userId,
    required this.bankAccountId,
    required this.superbeans,
    required this.dollarAmount,
    required this.paymentMethod,
    required this.status,
    this.remarks,
    this.transactionId,
    this.requestedAt,
    this.processedAt,
    this.accountHolderName,
    this.bankName,
    this.accountNumber,
    this.upiId,
  });

  String get accountLabel {
    if (upiId != null && upiId!.isNotEmpty) return upiId!;
    if (accountHolderName != null && accountHolderName!.isNotEmpty) {
      return accountHolderName!;
    }
    if (bankName != null && bankName!.isNotEmpty) return bankName!;
    return paymentMethod.toUpperCase();
  }

  String get accountDetail {
    if (upiId != null && upiId!.isNotEmpty) return 'UPI';
    final parts = <String>[
      if (bankName != null && bankName!.isNotEmpty) bankName!,
      if (accountNumber != null && accountNumber!.isNotEmpty)
        _maskAccountNumber(accountNumber!),
    ];
    return parts.isEmpty ? paymentMethod.toUpperCase() : parts.join(' • ');
  }

  static String _maskAccountNumber(String number) {
    if (number.length <= 4) return number;
    return '****${number.substring(number.length - 4)}';
  }

  factory WithdrawalHistoryItem.fromJson(Map<String, dynamic> json) {
    return WithdrawalHistoryItem(
      id: _int(json['id']),
      userId: _int(json['user_id']),
      bankAccountId: _int(json['bank_account_id']),
      superbeans: _int(json['superbeans']),
      dollarAmount: json['dollar_amount']?.toString() ?? '0',
      paymentMethod: json['payment_method'] as String? ?? '',
      status: json['status'] as String? ?? '',
      remarks: json['remarks'] as String?,
      transactionId: json['transaction_id'] as String?,
      requestedAt: _date(json['requested_at'] ?? json['created_at']),
      processedAt: _date(json['processed_at']),
      accountHolderName: json['account_holder_name'] as String?,
      bankName: json['bank_name'] as String?,
      accountNumber: json['account_number'] as String?,
      upiId: json['upi_id'] as String?,
    );
  }

  static int _int(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static DateTime? _date(dynamic value) {
    if (value == null) return null;
    return DateTime.tryParse(value.toString());
  }
}
