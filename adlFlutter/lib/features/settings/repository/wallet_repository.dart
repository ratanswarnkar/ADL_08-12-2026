import '../data_source/wallet_local_data_source.dart';
import '../models/wallet.dart';

class WalletRepository {
  final WalletLocalDataSource _localDataSource = WalletLocalDataSource();

  /// Get wallet for user
  Future<Wallet?> getWallet(int userId) async {
    return await _localDataSource.getWallet(userId);
  }

  /// Update wallet balance
  Future<void> updateWalletBalance({
    required int userId,
    required int diamonds,
    required int gold,
  }) async {
    await _localDataSource.updateWalletBalance(
      userId: userId,
      diamonds: diamonds,
      gold: gold,
    );
  }

  /// Add diamonds to wallet
  Future<void> addDiamonds(int userId, int diamondsToAdd) async {
    await _localDataSource.addDiamonds(userId, diamondsToAdd);
  }

  /// Add gold to wallet
  Future<void> addGold(int userId, int goldToAdd) async {
    await _localDataSource.addGold(userId, goldToAdd);
  }

  Future<bool> deductGold(int userId, int amount) async {
    return await _localDataSource.deductGold(userId, amount);
  }
}
