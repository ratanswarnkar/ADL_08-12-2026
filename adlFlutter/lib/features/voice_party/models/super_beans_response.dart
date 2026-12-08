class SuperBeansResponse {
  final bool status;
  final String message;
  final int superbeans;
  final String dollarValue;
  final bool isWithdrawal;

  const SuperBeansResponse({
    required this.status,
    required this.message,
    required this.superbeans,
    required this.dollarValue,
    required this.isWithdrawal,
  });

  factory SuperBeansResponse.fromJson(Map<String, dynamic> json) {
    return SuperBeansResponse(
      status: json['status'] == true || json['success'] == true,
      message: json['message'] as String? ?? '',
      superbeans: _parseInt(json['superbeans']),
      dollarValue:
          (json['dollar_value'] ?? json['dollarValue'])?.toString() ?? '',
      isWithdrawal:
          json['isWithdrawal'] == true || json['is_withdrawal'] == true,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
