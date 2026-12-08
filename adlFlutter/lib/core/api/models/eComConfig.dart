class EComConfig {
  bool? success;
  List<Category>? category;
  List<Subcategory>? subcategory;
  List<EcomBanner>? getEcommerceBanner;

  EComConfig({
    this.success,
    this.category,
    this.subcategory,
    this.getEcommerceBanner,
  });

  EComConfig.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['category'] != null) {
      category = <Category>[];
      json['category'].forEach((v) {
        category!.add(Category.fromJson(v));
      });
    }
    if (json['subcategory'] != null) {
      subcategory = <Subcategory>[];
      json['subcategory'].forEach((v) {
        subcategory!.add(Subcategory.fromJson(v));
      });
    }
    if (json['getEcommerceBanner'] != null) {
      getEcommerceBanner = <EcomBanner>[];
      json['getEcommerceBanner'].forEach((v) {
        getEcommerceBanner!.add(EcomBanner.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    if (category != null) {
      data['category'] = category!.map((v) => v.toJson()).toList();
    }
    if (subcategory != null) {
      data['subcategory'] = subcategory!.map((v) => v.toJson()).toList();
    }
    if (getEcommerceBanner != null) {
      data['getEcommerceBanner'] = getEcommerceBanner!
          .map((v) => v.toJson())
          .toList();
    }
    return data;
  }
}

class Category {
  int? id;
  String? name;
  String? slug;
  String? image;
  int? status;
  String? createdAt;
  String? updatedAt;

  Category({
    this.id,
    this.name,
    this.slug,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  Category.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    name = json['name'];
    slug = json['slug'];
    image = json['image'];
    status = _asInt(json['status']);
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['slug'] = slug;
    data['image'] = image;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class Subcategory {
  int? id;
  int? categoryId;
  String? name;
  String? slug;
  String? image;
  int? status;
  String? createdAt;
  String? updatedAt;

  Subcategory({
    this.id,
    this.categoryId,
    this.name,
    this.slug,
    this.image,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  Subcategory.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    categoryId = _asInt(json['category_id'] ?? json['categoryId']);
    name = json['name'];
    slug = json['slug'];
    image = json['image'];
    status = _asInt(json['status']);
    createdAt = json['created_at'];
    updatedAt = json['updated_at'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['category_id'] = categoryId;
    data['name'] = name;
    data['slug'] = slug;
    data['image'] = image;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

class EcomBanner {
  int? id;
  String? title;
  String? subtitle;
  String? image;
  String? link;
  String? type;
  int? position;
  String? startDate;
  String? endDate;
  int? status;
  String? createdAt;
  String? updatedAt;

  EcomBanner({
    this.id,
    this.title,
    this.subtitle,
    this.image,
    this.link,
    this.type,
    this.position,
    this.startDate,
    this.endDate,
    this.status,
    this.createdAt,
    this.updatedAt,
  });

  EcomBanner.fromJson(Map<String, dynamic> json) {
    id = _asInt(json['id']);
    title = json['title']?.toString();
    subtitle = json['subtitle']?.toString();
    image = json['image']?.toString();
    link = json['link']?.toString();
    type = json['type']?.toString();
    position = _asInt(json['position']);
    startDate = json['start_date']?.toString();
    endDate = json['end_date']?.toString();
    status = _asInt(json['status']);
    createdAt = json['created_at']?.toString();
    updatedAt = json['updated_at']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['subtitle'] = subtitle;
    data['image'] = image;
    data['link'] = link;
    data['type'] = type;
    data['position'] = position;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}

int? _asInt(dynamic value) {
  if (value == null) return null;
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value.toString());
}
