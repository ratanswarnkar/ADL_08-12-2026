import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/api/api_config.dart';
import '../../../core/api/models/eComConfig.dart' as ecom;

class EcomConfigRepository {
  static const _kEcomConfigKey = 'ecom_config';

  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: ApiConfig.baseUrlByEnvironment,
      connectTimeout: ApiConfig.connectTimeout,
      receiveTimeout: ApiConfig.receiveTimeout,
      sendTimeout: ApiConfig.sendTimeout,
      headers: ApiConfig.defaultHeaders,
    ),
  );

  Future<ecom.EComConfig?> fetchAndSaveConfig() async {
    try {
      final response = await _dio.get(ApiConfig.eComConfig);
      if (response.statusCode == 200) {
        final data = response.data;
        final Map<String, dynamic> jsonData = data is String
            ? jsonDecode(data)
            : data as Map<String, dynamic>;
        final config = ecom.EComConfig.fromJson(jsonData);
        await saveConfig(config);
        return config;
      }
    } catch (e) {
      debugPrint('EcomConfig fetch error: $e');
    }
    return await loadConfig();
  }

  Future<void> saveConfig(ecom.EComConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kEcomConfigKey, jsonEncode(config.toJson()));
  }

  Future<ecom.EComConfig?> loadConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_kEcomConfigKey);
    if (jsonStr == null) return null;
    try {
      return ecom.EComConfig.fromJson(
        jsonDecode(jsonStr) as Map<String, dynamic>,
      );
    } catch (_) {
      return null;
    }
  }

  Future<List<ecom.Category>> getCategories({int limit = 5}) async {
    final cfg = await loadConfig();
    if (cfg == null || cfg.category == null) return <ecom.Category>[];
    return cfg.category!.take(limit).toList();
  }

  Future<List<ecom.Category>> getAllCategories() async {
    final cfg = await loadConfig();
    if (cfg == null || cfg.category == null) return <ecom.Category>[];
    return cfg.category!;
  }

  Future<List<ecom.Subcategory>> getSubcategoriesForCategory(
    int categoryId,
  ) async {
    final cfg = await loadConfig();
    if (cfg == null || cfg.subcategory == null) return <ecom.Subcategory>[];
    return cfg.subcategory!.where((s) => s.categoryId == categoryId).toList();
  }

  Future<List<ecom.EcomBanner>> getBannersByType(String type) async {
    final cfg = await loadConfig();
    final banners = cfg?.getEcommerceBanner ?? <ecom.EcomBanner>[];
    if (banners.isEmpty) return <ecom.EcomBanner>[];

    final normalizedType = type.trim().toLowerCase();
    final filtered = banners.where((banner) {
      final bannerType = (banner.type ?? '').trim().toLowerCase();
      final isActive = (banner.status ?? 0) == 1;
      return isActive && bannerType == normalizedType;
    }).toList();

    filtered.sort((a, b) {
      final p1 = a.position ?? 99999;
      final p2 = b.position ?? 99999;
      return p1.compareTo(p2);
    });

    return filtered;
  }

  Future<List<String>> getBannerImagesByType(String type) async {
    final filtered = await getBannersByType(type);
    return filtered
        .map((b) => (b.image ?? '').trim())
        .where((img) => img.isNotEmpty)
        .toList();
  }
}
