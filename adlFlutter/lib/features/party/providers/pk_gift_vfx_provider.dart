import 'package:flutter_riverpod/legacy.dart';

/// Fired when a PK gift should show the same throw as live gifts (e.g. from
/// [pk:score_update] with [gift_value], or the host screen routes local sends here).
class PkGiftVfxEvent {
  PkGiftVfxEvent({
    required this.id,
    required this.giftValue,
    this.senderId,
    this.giftCatalogId,
  });

  final int id;
  final int giftValue;
  final int? senderId;
  /// Room gift catalog id when known — same [coinValue] can be many gifts; prefer this for art.
  final int? giftCatalogId;
}

class PkGiftVfxNotifier extends StateNotifier<PkGiftVfxEvent?> {
  PkGiftVfxNotifier() : super(null);
  int _seq = 0;

  void fire(
    int giftValue,
    int? senderId, {
    int? giftCatalogId,
  }) {
    if (giftValue <= 0) return;
    _seq++;
    state = PkGiftVfxEvent(
      id: _seq,
      giftValue: giftValue,
      senderId: senderId,
      giftCatalogId: giftCatalogId,
    );
  }

  void clear() => state = null;
}

final pkGiftVfxEventProvider =
    StateNotifierProvider<PkGiftVfxNotifier, PkGiftVfxEvent?>(
  (ref) => PkGiftVfxNotifier(),
);
