class VIPLevelPrivileges {
  int? id;
  String? name;
  String? icon;
  int? status;
  String? createdAt;

  VIPLevelPrivileges(
      {this.id, this.name, this.icon, this.status, this.createdAt});

  VIPLevelPrivileges.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    icon = json['icon'];
    status = json['status'];
    createdAt = json['created_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['icon'] = icon;
    data['status'] = status;
    data['created_at'] = createdAt;
    return data;
  }
}
