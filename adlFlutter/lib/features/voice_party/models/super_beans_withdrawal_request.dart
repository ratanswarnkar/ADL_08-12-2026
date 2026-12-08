class WithdrawalRequest {
  final int userId;
  final int bankAccountId;
  final num amount;

  const WithdrawalRequest({
    required this.userId,
    required this.bankAccountId,
    required this.amount,
  });

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'bank_account_id': bankAccountId,
        'amount': amount,
      };
}
