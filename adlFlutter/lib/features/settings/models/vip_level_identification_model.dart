class VIPLevelIdentificationModel {
  int? id;
  int? levelId;
  String? identificationName;
  String? identificationImage;
  int? status;
  String? createdAt;

  VIPLevelIdentificationModel(
      {this.id,
        this.levelId,
        this.identificationName,
        this.identificationImage,
        this.status,
        this.createdAt});

  VIPLevelIdentificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    levelId = json['level_id'];
    identificationName = json['identification_name'];
    identificationImage = json['identification_image'];
    status = json['status'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['level_id'] = levelId;
    data['identification_name'] = identificationName;
    data['identification_image'] = identificationImage;
    data['status'] = status;
    data['created_at'] = createdAt;
    return data;
  }
}
