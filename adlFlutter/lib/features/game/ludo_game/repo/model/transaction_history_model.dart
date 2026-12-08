class TransactionHistoryModel {
  TransactionHistoryModel({
    required this.transactions,
    required this.meta,
  });

  final List<Transaction> transactions;
  final Meta? meta;

  factory TransactionHistoryModel.fromJson(Map<String, dynamic> json){
    return TransactionHistoryModel(
      transactions: json["transactions"] == null ? [] : List<Transaction>.from(json["transactions"]!.map((x) => Transaction.fromJson(x))),
      meta: json["meta"] == null ? null : Meta.fromJson(json["meta"]),
    );
  }

}

class Meta {
  Meta({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  final int? page;
  final int? limit;
  final int? total;
  final int? totalPages;

  factory Meta.fromJson(Map<String, dynamic> json){
    return Meta(
      page: json["page"],
      limit: json["limit"],
      total: json["total"],
      totalPages: json["total_pages"],
    );
  }

}

class Transaction {
  Transaction({
    required this.id,
    required this.userId,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountType,
    required this.type,
    required this.referenceId,
    required this.createdAt,
  });

  final int? id;
  final int? userId;
  final String? title;
  final String? subtitle;
  final String? amount;
  final String? amountType;
  final String? type;
  final dynamic referenceId;
  final dynamic createdAt;

  factory Transaction.fromJson(Map<String, dynamic> json){
    return Transaction(
      id: json["id"],
      userId: json["user_id"],
      title: json["title"],
      subtitle: json["subtitle"],
      amount: json["amount"],
      amountType: json["amount_type"],
      type: json["type"],
      referenceId: json["reference_id"],
      createdAt: DateTime.tryParse(json["created_at"] ?? ""),
    );
  }

}
