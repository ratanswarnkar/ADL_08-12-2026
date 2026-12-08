import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:state_notifier/state_notifier.dart';

import '../models/agency.dart';
import '../repository/agency_repository.dart';

final agenciesProvider =
    StateNotifierProvider<AgenciesNotifier, AsyncValue<List<Agency>>>((ref) {
      return AgenciesNotifier();
    });

class AgenciesNotifier extends StateNotifier<AsyncValue<List<Agency>>> {
  final AgencyRepository _repository = AgencyRepository();

  int _page = 1;
  int _limit = 10;
  String? _search;
  String? _status;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  List<Agency> _agencies = [];

  AgenciesNotifier() : super(const AsyncValue.loading()) {
    fetchAgencies();
  }

  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  String? get search => _search;

  Future<void> fetchAgencies({
    int page = 1,
    int limit = 10,
    String? search,
    String? status,
    bool append = false,
  }) async {
    if (!append) {
      state = const AsyncValue.loading();
      _agencies = [];
      _page = page;
      _limit = limit;
      _search = search;
      _status = status;
      _hasMore = true;
    }

    try {
      final response = await _repository.fetchAllAgencies(
        page: page,
        limit: limit,
        search: search ?? _search,
        status: status ?? _status,
      );

      if (response.isSuccess && response.data != null) {
        final raw = response.data!;
        final listRaw = raw['data'];
        final agenciesData = listRaw is List
            ? listRaw.whereType<Map<String, dynamic>>().toList()
            : <Map<String, dynamic>>[];

        final agencies = agenciesData.map(Agency.fromJson).toList();

        if (append) {
          _agencies = [..._agencies, ...agencies];
        } else {
          _agencies = agencies;
        }

        final pagination = raw['pagination'];
        if (pagination is Map<String, dynamic>) {
          final totalPages = pagination['totalPages'];
          final currentPage = pagination['page'];
          final parsedTotalPages = totalPages is int
              ? totalPages
              : int.tryParse('$totalPages') ?? 1;
          final parsedPage = currentPage is int
              ? currentPage
              : int.tryParse('$currentPage') ?? page;
          _hasMore = parsedPage < parsedTotalPages;
          _page = parsedPage;
        } else {
          _hasMore = agencies.length >= limit;
          _page = page;
        }

        state = AsyncValue.data(List<Agency>.from(_agencies));
      } else {
        state = AsyncValue.error(
          response.error?.message ?? 'Failed to fetch agencies',
          StackTrace.current,
        );
      }
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
    }
  }

  Future<void> searchAgencies(String query) async {
    await fetchAgencies(page: 1, limit: _limit, search: query, status: _status);
  }

  Future<void> loadMore() async {
    if (!_hasMore || _isLoadingMore) return;
    _isLoadingMore = true;
    try {
      await fetchAgencies(
        page: _page + 1,
        limit: _limit,
        search: _search,
        status: _status,
        append: true,
      );
    } finally {
      _isLoadingMore = false;
    }
  }

  Future<void> refresh() async {
    await fetchAgencies(
      page: 1,
      limit: _limit,
      search: _search,
      status: _status,
    );
  }
}
