import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../settings/models/gift_category.dart';
import '../../settings/models/gift.dart';
import '../data_source/gift_transaction_local_data_source.dart';
import '../data_source/store_local_data_source.dart';
import '../models/gift_transaction.dart';

/// Provider for gift transactions
final giftTransactionsProvider = FutureProvider.family<List<GiftTransaction>, int>(
  (ref, userId) async {
    final dataSource = GiftTransactionLocalDataSource();
    return await dataSource.getGiftTransactions(userId);
  },
);

/// Provider for available gift transactions only
final availableGiftTransactionsProvider = FutureProvider.family<List<GiftTransaction>, int>(
  (ref, userId) async {
    final dataSource = GiftTransactionLocalDataSource();
    return await dataSource.getAvailableGiftTransactions(userId);
  },
);

/// Grouped structure: category with its purchased items (transaction + gift)
class PurchasedGiftsByCategory {
  final GiftCategory category;
  final List<({GiftTransaction transaction, Gift gift})> items;

  PurchasedGiftsByCategory({required this.category, required this.items});
}

/// Provider for purchased gifts grouped by category (for Backpack category-wise layout)
final purchasedGiftsByCategoryProvider =
    FutureProvider.family<List<PurchasedGiftsByCategory>, int>((ref, userId) async {
  final transactions = await ref.watch(giftTransactionsProvider(userId).future);
  final storeDataSource = StoreLocalDataSource();
  final gifts = await storeDataSource.getGifts();
  final categories = await storeDataSource.getGiftCategories();

  final giftMap = {for (var g in gifts) g.id: g};

  final Map<int, List<({GiftTransaction transaction, Gift gift})>> grouped = {};
  for (final t in transactions) {
    final gift = giftMap[t.giftId];
    if (gift == null) continue;
    grouped.putIfAbsent(gift.categoryId, () => []).add((transaction: t, gift: gift));
  }

  final result = <PurchasedGiftsByCategory>[];
  final usedCategoryIds = <int>{};
  for (final cat in categories) {
    usedCategoryIds.add(cat.id);
    result.add(
      PurchasedGiftsByCategory(
        category: cat,
        items: grouped[cat.id] ?? [],
      ),
    );
  }

  // Show purchased gifts whose category is missing from the local catalog
  // (common after reinstall before config has fully loaded).
  for (final entry in grouped.entries) {
    if (usedCategoryIds.contains(entry.key) || entry.value.isEmpty) continue;
    final firstGift = entry.value.first.gift;
    result.add(
      PurchasedGiftsByCategory(
        category: GiftCategory(
          id: entry.key,
          name: firstGift.icon.isNotEmpty ? firstGift.icon : firstGift.name,
          icon: firstGift.icon,
          sortOrder: 999,
          status: 1,
          createdAt: firstGift.createdAt,
        ),
        items: entry.value,
      ),
    );
  }
  return result;
});
