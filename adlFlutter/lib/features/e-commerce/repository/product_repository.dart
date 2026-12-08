import '../data_source/product_remote_data_source.dart';
import '../model/product_details.dart';
import '../models/product.dart';
import 'ecom_config_repo.dart';

class ProductRepository {
  final ProductRemoteDataSource _remote = ProductRemoteDataSource();
  final EcomConfigRepository _configRepo = EcomConfigRepository();

  static final Map<int, Future<ProductSectionsPayload?>> _inFlightSections = {};
  static final Map<int, ProductSectionsPayload> _recentPayloads = {};
  static final Map<int, DateTime> _recentFetchTimes = {};
  static const Duration _titleReuseWindow = Duration(seconds: 5);

  static Map<String, List<Product>> _emptySections() => <String, List<Product>>{
        'topRated': <Product>[],
        'topSelling': <Product>[],
        'all': <Product>[],
      };

  Future<ProductSectionsPayload?> _fetchSectionsPayload({
    required int limit,
  }) async {
    final existing = _inFlightSections[limit];
    if (existing != null) {
      return existing;
    }

    final future = () async {
      try {
        final resp = await _remote.fetchProductSections(page: 1, limit: limit);
        if (resp.isSuccess && resp.data != null) {
          _recentPayloads[limit] = resp.data!;
          _recentFetchTimes[limit] = DateTime.now();
          return resp.data!;
        }
        return null;
      } catch (_) {
        return null;
      } finally {
        _inFlightSections.remove(limit);
      }
    }();

    _inFlightSections[limit] = future;
    return future;
  }

  /// Returns list of products. On error returns empty list.
  Future<List<Product>> getProducts({int limit = 6, int page = 1}) async {
    final resp = await _remote.fetchProducts(page: page, limit: limit);
    if (resp.isSuccess && resp.data != null) {
      return resp.data!;
    }
    return <Product>[];
  }

  /// Returns backend-classified product sections (`topRated`, `topSelling`, `all`).
  Future<Map<String, List<Product>>> getSections({int limit = 6}) async {
    final payload = await _fetchSectionsPayload(limit: limit);
    if (payload == null) {
      return _emptySections();
    }
    return <String, List<Product>>{
      'topRated': payload.sections['topRated'] ?? <Product>[],
      'topSelling': payload.sections['topSelling'] ?? <Product>[],
      'all': payload.sections['all'] ?? <Product>[],
    };
  }

  /// Returns optional section heading from backend product listing if present.
  /// Reuses a recent/in-flight `getSections` response to avoid duplicate API calls.
  Future<String> getSectionsTitle({int limit = 6}) async {
    final inFlight = _inFlightSections[limit];
    if (inFlight != null) {
      final payload = await inFlight;
      return payload?.title ?? '';
    }

    final cachedAt = _recentFetchTimes[limit];
    final cachedPayload = _recentPayloads[limit];
    if (cachedAt != null &&
        cachedPayload != null &&
        DateTime.now().difference(cachedAt) <= _titleReuseWindow) {
      return cachedPayload.title;
    }

    final payload = await _fetchSectionsPayload(limit: limit);
    return payload?.title ?? '';
  }

  /// Returns active e-commerce banner URLs from `/api/ecommerce/config`.
  Future<List<String>> getBanners({int limit = 20}) async {
    try {
      var cfg = await _configRepo.loadConfig();
      cfg ??= await _configRepo.fetchAndSaveConfig();
      final banners = cfg?.getEcommerceBanner;
      if (banners == null || banners.isEmpty) {
        return <String>[];
      }

      final active = banners.where((b) => (b.status ?? 0) == 1).toList()
        ..sort((a, b) => (a.position ?? 99999).compareTo(b.position ?? 99999));

      final urls = <String>[];
      for (final banner in active) {
        final image = (banner.image ?? '').trim();
        if (image.isNotEmpty && !urls.contains(image)) {
          urls.add(image);
          if (urls.length >= limit) break;
        }
      }
      return urls;
    } catch (_) {
      return <String>[];
    }
  }

  /// Fetch product details by id. Returns null on error.
  Future<ProductDetail?> getProductDetail(int id, {int? userId}) async {
    final resp = await _remote.fetchProductDetail(id, userId: userId);
    if (resp.isSuccess && resp.data != null) return resp.data!;
    return null;
  }
}
