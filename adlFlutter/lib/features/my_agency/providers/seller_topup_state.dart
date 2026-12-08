enum SellerTopupStatus { initial, loading, success, error }

class SellerTopupState {
  final SellerTopupStatus status;
  final String? errorMessage;
  final String? successMessage;
  final int? goldAmount;
  final String? orderNumber;

  const SellerTopupState({
    this.status = SellerTopupStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.goldAmount,
    this.orderNumber,
  });

  SellerTopupState copyWith({
    SellerTopupStatus? status,
    String? errorMessage,
    String? successMessage,
    int? goldAmount,
    String? orderNumber,
  }) {
    return SellerTopupState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      goldAmount: goldAmount ?? this.goldAmount,
      orderNumber: orderNumber ?? this.orderNumber,
    );
  }
}
