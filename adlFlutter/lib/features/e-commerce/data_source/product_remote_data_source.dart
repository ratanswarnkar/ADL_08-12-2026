import 'package:grandMastii/core/api/api_client.dart';
import 'package:grandMastii/core/api/api_config.dart';
import 'package:grandMastii/core/api/models/api_response.dart';
import '../models/product.dart';
import '../model/product_details.dart';

class ProductSectionsPayload {
  final Map<String, List<Product>> sections;
  final String title;

  const ProductSectionsPayload({
    required this.sections,
    this.title = '',
  });
}

class ProductRemoteDataSource {
  final ApiClient _apiClient = ApiClient.instance;

  List<Product> _parseProductList(dynamic rawList) {
    if (rawList is! List) return <Product>[];
    final products = <Product>[];
    for (final entry in rawList) {
      if (entry is Map<String, dynamic>) {
        products.add(Product.fromJson(entry));
      } else if (entry is Map) {
        products.add(Product.fromJson(Map<String, dynamic>.from(entry)));
      } else if (entry is String) {
        products.add(Product.fromJson({'id': 0, 'title': entry}));
      } else if (entry != null) {
        products.add(Product(id: 0, title: entry.toString()));
      }
    }
    return products;
  }

  String _extractSectionTitle(
    Map<String, dynamic> root,
    Map<String, dynamic>? dataMap,
  ) {
    const candidateKeys = [
      'section_title',
      'sectionTitle',
      'sections_title',
      'sectionsTitle',
      'heading',
      'title',
    ];
    for (final source in [if (dataMap != null) dataMap, root]) {
      for (final key in candidateKeys) {
        final value = source[key];
        if (value is String && value.trim().isNotEmpty) {
          return value.trim();
        }
      }
    }
    return '';
  }

  /// Fetch sectioned product listing (`topRated`, `topSelling`, `all`) from backend.
  Future<ApiResponse<ProductSectionsPayload>> fetchProductSections({
    int page = 1,
    int limit = 10,
  }) async {
    try {
      await _apiClient.initialize();

      final query = '?page=$page&limit=$limit';
      final response = await _apiClient.get<dynamic>(
        ApiConfig.eComProducts + query,
      );

      if (response.isSuccess && response.data != null) {
        try {
          final raw = response.data!;
          var topRated = <Product>[];
          var topSelling = <Product>[];
          var all = <Product>[];
          var title = '';

          if (raw is List) {
            all = _parseProductList(raw);
          } else if (raw is Map) {
            final rawMap = Map<String, dynamic>.from(raw);
            final dataNode = rawMap['data'];
            if (dataNode is Map) {
              final dataMap = Map<String, dynamic>.from(dataNode);
              topRated = _parseProductList(
                dataMap['topRated'] ?? dataMap['top_rated'],
              );
              topSelling = _parseProductList(
                dataMap['topSelling'] ?? dataMap['top_selling'],
              );
              all = _parseProductList(
                dataMap['products'] ?? dataMap['all'] ?? dataMap['items'],
              );
              title = _extractSectionTitle(rawMap, dataMap);
            } else if (dataNode is List) {
              all = _parseProductList(dataNode);
              title = _extractSectionTitle(rawMap, null);
            } else {
              topRated = _parseProductList(
                rawMap['topRated'] ?? rawMap['top_rated'],
              );
              topSelling = _parseProductList(
                rawMap['topSelling'] ?? rawMap['top_selling'],
              );
              final listCandidate =
                  rawMap['products'] ?? rawMap['all'] ?? rawMap['items'];
              if (listCandidate is List) {
                all = _parseProductList(listCandidate);
              } else if (topRated.isEmpty && topSelling.isEmpty) {
                final firstList = rawMap.values.firstWhere(
                  (v) => v is List,
                  orElse: () => null,
                );
                if (firstList is List) {
                  all = _parseProductList(firstList);
                }
              }
              title = _extractSectionTitle(rawMap, null);
            }
          }

          return ApiResponse.success(
            ProductSectionsPayload(
              sections: <String, List<Product>>{
                'topRated': topRated,
                'topSelling': topSelling,
                'all': all,
              },
              title: title,
            ),
            response.statusCode,
          );
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse products: $e'),
          );
        }
      }

      return ApiResponse.error(
        response.error ?? ApiError.networkError('Failed to fetch products'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }

  /// Fetch products from backend. Handles both sectioned and flat list responses.
  Future<ApiResponse<List<Product>>> fetchProducts({
    int page = 1,
    int limit = 10,
  }) async {
    final resp = await fetchProductSections(page: page, limit: limit);
    if (!resp.isSuccess || resp.data == null) {
      return ApiResponse.error(
        resp.error ?? ApiError.networkError('Failed to fetch products'),
      );
    }

    final sections = resp.data!.sections;
    final allProducts = sections['all'] ?? const <Product>[];
    if (page > 1) {
      return ApiResponse.success(allProducts, resp.statusCode);
    }

    final merged = <Product>[];
    final seenIds = <int>{};
    for (final list in [
      sections['topRated'] ?? const <Product>[],
      sections['topSelling'] ?? const <Product>[],
      allProducts,
    ]) {
      for (final product in list) {
        if (product.id > 0) {
          if (seenIds.add(product.id)) {
            merged.add(product);
          }
        } else {
          merged.add(product);
        }
      }
    }

    return ApiResponse.success(merged, resp.statusCode);
  }

  /// Fetch product details by id using central ApiConfig path.
  Future<ApiResponse<ProductDetail>> fetchProductDetail(
    int id, {
    int? userId,
  }) async {
    try {
      await _apiClient.initialize();

      final path = ApiConfig.eComProductDetails(id, userId: userId);
      final response = await _apiClient.get<dynamic>(path);

      if (response.isSuccess && response.data != null) {
        try {
          final raw = response.data!;
          Map<String, dynamic> map;
          if (raw is Map<String, dynamic>) {
            if (raw['data'] is Map<String, dynamic>) {
              map = raw['data'] as Map<String, dynamic>;
            } else if (raw['data'] is Map) {
              map = Map<String, dynamic>.from(raw['data'] as Map);
            } else {
              map = raw;
            }
          } else if (raw is Map) {
            final rawMap = Map<String, dynamic>.from(raw);
            if (rawMap['data'] is Map) {
              map = Map<String, dynamic>.from(rawMap['data'] as Map);
            } else {
              map = rawMap;
            }
          } else {
            return ApiResponse.error(
              ApiError.clientError('Unexpected product details payload'),
            );
          }

          final detail = ProductDetail.fromJson(map);
          return ApiResponse.success(detail, response.statusCode);
        } catch (e) {
          return ApiResponse.error(
            ApiError.clientError('Failed to parse product details: $e'),
          );
        }
      }

      return ApiResponse.error(
        response.error ??
            ApiError.networkError('Failed to fetch product details'),
      );
    } catch (e) {
      return ApiResponse.error(
        ApiError.networkError('Unexpected error: ${e.toString()}'),
      );
    }
  }
}
