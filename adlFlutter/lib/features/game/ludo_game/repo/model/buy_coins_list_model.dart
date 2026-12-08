/// Free + default entry tiers merged with [fromApi] (unique amounts, sorted).
List<BetValueModel> mergeLudoEntryPackages(List<BetValueModel>? fromApi) {
  const fallbackAmounts = [0, 50, 100, 200, 500, 1000, 5000];
  int parseAmt(dynamic a) {
    if (a == null) return 0;
    return double.tryParse(a.toString())?.toInt() ?? 0;
  }

  final amounts = <int>{};
  for (final f in fallbackAmounts) {
    amounts.add(f);
  }
  for (final p in fromApi ?? const <BetValueModel>[]) {
    amounts.add(parseAmt(p.amount));
  }

  final sorted = amounts.toList()..sort();
  return sorted.map((a) => BetValueModel(id: a, amount: a)).toList();
}

class BetValueModel {
  BetValueModel({
    required this.id,
    required this.amount,
  });

  final dynamic id;
  final dynamic amount;

  factory BetValueModel.fromJson(Map<String, dynamic> json){
    return BetValueModel(
      id: json["id"],
      amount: json["amount"],
    );
  }

}
