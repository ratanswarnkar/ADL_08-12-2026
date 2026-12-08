enum SellerTransferStatus { initial, loading, success, error }

class SellerTransferState {
  final SellerTransferStatus status;
  final String? errorMessage;
  final String? successMessage;
  final String? orderNumber;

  const SellerTransferState({
    this.status = SellerTransferStatus.initial,
    this.errorMessage,
    this.successMessage,
    this.orderNumber,
  });

  SellerTransferState copyWith({
    SellerTransferStatus? status,
    String? errorMessage,
    String? successMessage,
    String? orderNumber,
  }) {
    return SellerTransferState(
      status: status ?? this.status,
      errorMessage: errorMessage ?? this.errorMessage,
      successMessage: successMessage ?? this.successMessage,
      orderNumber: orderNumber ?? this.orderNumber,
    );
  }
}
