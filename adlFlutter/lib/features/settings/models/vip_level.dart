class VIPLevelsModel {
  int? id;
  String? levelName;
  String? levelImage;
  String? levelBg;
  String? availblePrivillages;
  int? status;
  int? validity;
  String? validityType;
  int? amount;
  String? createdAt;

  VIPLevelsModel({
    this.id,
    this.levelName,
    this.levelImage,
    this.levelBg,
    this.availblePrivillages,
    this.status,
    this.validity,
    this.validityType,
    this.amount,
    this.createdAt,
  });

  VIPLevelsModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    levelName = json['level_name'];
    levelImage = json['level_image'];
    levelBg = json['level_bg'];
    availblePrivillages = json['availble_privillages'];
    status = json['status'];
    validity = json['validity'];
    validityType = json['validity_type'];
    amount = json['amount'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['level_name'] = levelName;
    data['level_image'] = levelImage;
    data['level_bg'] = levelBg;
    data['availble_privillages'] = availblePrivillages;
    data['status'] = status;
    data['validity'] = validity;
    data['validity_type'] = validityType;
    data['amount'] = amount;
    data['created_at'] = createdAt;
    return data;
  }
}
