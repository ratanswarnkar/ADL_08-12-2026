class CallConnectedRequirement {
  final int id;
  final String type;
  final int minQuantity;
  final int status;

  CallConnectedRequirement({
    required this.id,
    required this.type,
    required this.minQuantity,
    required this.status,
  });

  factory CallConnectedRequirement.fromJson(Map<String, dynamic> json) {
    return CallConnectedRequirement(
      id: json['id'] as int,
      type: json['type'] as String? ?? '',
      minQuantity: json['min_quantity'] as int,
      status: json['status'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'min_quantity': minQuantity,
      'status': status,
    };
  }
}