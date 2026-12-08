import 'package:flutter/foundation.dart';

import '../../../../auth/repository/auth_repository.dart';
import '../../repo/auth_repo.dart' as ludo_game;
import '../../repo/model/buy_coins_list_model.dart';
import '../../repo/model/get_coin_value_model.dart';
import '../../repo/model/profile_model.dart';
import '../../repo/model/transaction_history_model.dart';
import '../../res/api_urls.dart';

// ─────────────────────────────────────────────────────
class ProfileProvider extends ChangeNotifier {
  // ignore: unused_field — reserved for profile / wallet APIs when re-enabled
  final AuthRepository _repo = AuthRepository();
  final ludo_game.AuthRepository _ludoAuthRepo = ludo_game.AuthRepository();

  // ── Profile state ─────────────────────────
  ProfileModel? _profile;
  bool _profileLoading = false;

  // ── Edit profile state ────────────────────
  bool _editLoading = false;
  bool _editSuccess = false;
  // ── Avatar state ──────────────────────────
  bool _avatarLoading = false;

  // ── Coin packs state ─────────────────────
  List<BetValueModel>? _betValueModel;
  List<GetCoinValueModel>? _getCoinsValueModel;
  bool _betLoading = false;

  // ═════════════════════════════════════════
  //  GETTERS — Profile
  // ═════════════════════════════════════════
  bool get profileLoading => _profileLoading;
  ProfileModel? get profileData => _profile;

  // Common shortcuts
  String get userName => _profile?.username ?? 'Ludo King';
  String get userMobile => _profile?.mobile ?? '';
  String get userPhone => userMobile.isNotEmpty ? '+91 $userMobile' : '';
  dynamic get coins => _profile?.coins ?? 0;
  double get walletAmount => double.tryParse(_profile?.wallet ?? '0') ?? 0.0;

  // Stats shortcuts
  dynamic get gamesPlayed => _profile?.stats?.totalPlayed ?? 0;
  dynamic get gamesWon => _profile?.stats?.totalWon ?? 0;
  dynamic get gamesLost => _profile?.stats?.totalLost ?? 0;
  dynamic get level => _profile?.stats?.level ?? 0;
  String get winRate => _profile?.stats?.winRate ?? '0%';

  // Avatars
  List<Avatar> get apiAvatars => _profile?.avatars ?? [];

  Avatar? _selectedAvatar;

  Avatar? get selectedAvatar {
    if (_selectedAvatar != null) return _selectedAvatar;
    if (apiAvatars.isEmpty) return null;
    final selected = apiAvatars.where((a) => a.isSelected == 1).toList();
    if (selected.isNotEmpty) return selected.first;
    return apiAvatars.first;
  }

  String avatarUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    final p = path.startsWith('/') ? path : '/$path';
    return '${ApiUrls.publicOrigin}$p';
  }

  String get currentAvatarUrl => avatarUrl(selectedAvatar?.avatar);

  void selectAvatarLocally(Avatar avatar) {
    _selectedAvatar = avatar;
    notifyListeners();
  }

  // ── Edit profile getters ──────────────────
  bool get editLoading => _editLoading;
  bool get editSuccess => _editSuccess;

  // ── Avatar getters ────────────────────────
  bool get avatarLoading => _avatarLoading;

  // ── Coin pack getters ─────────────────────
  List<BetValueModel>? get betValueModel => _betValueModel;
  List<GetCoinValueModel>? get getCoinsValueModel => _getCoinsValueModel;
  bool get betLoading => _betLoading;

  /// Avoid repeated GET when opening multiple sheets / rebuilds in one session.
  bool _betValuesFetchDone = false;

  // ═════════════════════════════════════════
  //  FETCH PROFILE
  // ═════════════════════════════════════════
  // Future<void> fetchProfile() async {
  //   _profileLoading = true;
  //   notifyListeners();
  //   try {
  //     final data = await _repo.profileApi();
  //     if (data.statusCode == 200) {
  //       _profile = data.data;
  //     } else {}
  //   } catch (e) {
  //     if (kDebugMode) print('fetchProfile error: $e');
  //   }
  //   _profileLoading = false;
  //   notifyListeners();
  // }

  // ── Refresh (pull-to-refresh etc) ─────────
  // Future<void> refreshProfile() => fetchProfile();

  //  Future<bool> updateProfile({String? username}) async {
  //   if (selectedAvatar == null) return false;
  //
  //   _editLoading = true;
  //   _editSuccess = false;
  //   notifyListeners();
  //   try {
  //     final body = <String, dynamic>{'avatar_id': selectedAvatar!.id};
  //     if (username != null && username.trim().isNotEmpty) {
  //       body['username'] = username.trim();
  //     }
  //     await _repo.updateProfileAPi(body);
  //     await fetchProfile();
  //     _editSuccess = true;
  //     _editLoading = false;
  //     notifyListeners();
  //     return true;
  //   } catch (e) {
  //     _editLoading = false;
  //     notifyListeners();
  //     return false;
  //   }
  // }

  void resetEditState() {
    _editSuccess = false;
    notifyListeners();
  }

  // ═════════════════════════════════════════
  //  COIN PACKS
  // ═════════════════════════════════════════
  /// Bet / entry amounts for Ludo online (create room chips, etc.).
  /// Runs at most once per session unless [force] is true (e.g. after login).
  Future<void> fetchBetValues({bool force = false}) async {
    if (!force && _betValuesFetchDone) return;
    if (_betLoading) return;
    _betLoading = true;
    notifyListeners();
    try {
      final response = await _ludoAuthRepo.buyCoinsListApi();
      if (response.isSuccess && response.data != null) {
        _betValueModel = response.data;
      } else if (kDebugMode) {
        print('fetchBetValues: ${response.message}');
      }
    } catch (e) {
      if (kDebugMode) print('fetchBetValues error: $e');
    } finally {
      _betValuesFetchDone = true;
      _betLoading = false;
      notifyListeners();
    }
  }

  // Future<void> getCoinValueApi() async {
  //   _betLoading = true;
  //   notifyListeners();
  //
  //   try {
  //     final response = await _repo.getCoinsValueApi();
  //
  //     if (response.isSuccess) {
  //       _getCoinsValueModel = response.data;
  //     } else {
  //       if (kDebugMode) {
  //         print("Coin Error: ${response.message}");
  //       }
  //     }
  //   } catch (e) {
  //     if (kDebugMode) print('fetchCoinPacks error: $e');
  //   }
  //
  //   _betLoading = false;
  //   notifyListeners();
  // }
  // ═════════════════════════════════════════
  //  LOCAL COIN UPDATE

  // ═════════════════════════════════════════
  void updateCoinsLocally(int newCoins) {
    if (_profile == null) return;
    // _profile!.data!.coins = newCoins;
    notifyListeners();
  }

  // ═════════════════════════════════════════
  //  CLEAR — Logout pe call karo
  // ═════════════════════════════════════════

  void clear() {
    _profile = null;
    _editSuccess = false;
    _betValueModel = null;
    _getCoinsValueModel = null;
    _betValuesFetchDone = false;
    notifyListeners();
  }

  // ── Transaction History State ──
  TransactionHistoryModel? _transactionHistory;
  TransactionHistoryModel? get transactionHistory => _transactionHistory;

  bool _txLoading = false;
  bool get txLoading => _txLoading;

  bool _txHasMore = true; // aur pages hain?
  bool get txHasMore => _txHasMore;

  int _txCurrentPage = 1;
  final int _txLimit = 20;

  // Future<void> fetchTransactionHistory({bool reset = false}) async {
  //   if (_txLoading) return;
  //
  //   if (reset) {
  //     _txCurrentPage = 1;
  //     _txHasMore = true;
  //   }
  //
  //   if (!_txHasMore) return;
  //
  //   _txLoading = true;
  //   notifyListeners();
  //
  //   try {
  //     final response = await _repo.getTransactionHistoryApi(
  //       page: _txCurrentPage.toString(),
  //       limit: _txLimit.toString(),
  //     );
  //     print(response.data?.transactions.length);
  //     print(response);
  //
  //     if (response.isSuccess && response.data != null) {
  //       final newData = response.data!;
  //
  //       if (reset || _transactionHistory == null) {
  //         _transactionHistory = newData;
  //       } else {
  //         final existingList = _transactionHistory?.transactions ?? [];
  //         final incomingList = newData.transactions;
  //
  //         _transactionHistory = TransactionHistoryModel(
  //           transactions: [...existingList, ...incomingList],
  //           meta: newData.meta,
  //         );
  //       }
  //
  //       if (newData.transactions.length < _txLimit) {
  //         _txHasMore = false;
  //       } else {
  //         _txCurrentPage++;
  //       }
  //     } else {
  //       if (kDebugMode) print('TX Error: ${response.message}');
  //     }
  //   } catch (e) {
  //     // Isse aapko exact line mil jayegi console mein
  //     if (kDebugMode) print('fetchTransactionHistory error: $e');
  //   } finally {
  //     _txLoading = false;
  //     notifyListeners();
  //   }
  // }
}
