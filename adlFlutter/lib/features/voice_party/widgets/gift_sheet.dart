import 'dart:async';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/voice_party/models/room_member.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/features/voice_party/widgets/send_gift_sheet.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:logger/logger.dart';
import '../../../core/routes/route_name.dart';
import '../../../core/theme/back_ground_theme.dart';
import '../../../features/settings/providers/wallet_provider.dart';
import '../../../features/settings/providers/config_provider.dart';
import '../../../features/room_gifts/models/room_gift.dart';
import '../../../features/room_gifts/models/room_gift_category.dart';
import '../providers/lucky_gift_animation_provider.dart';
import '../../../features/room_gifts/models/room_gift_subcategory.dart';
import '../../../features/room_gifts/models/room_gift_state.dart';
import '../../../features/room_gifts/providers/room_gift_provider.dart';
import '../../../features/room_gifts/repository/room_gift_repository.dart';

class GiftSheet extends ConsumerStatefulWidget {
  final int? receiverId; // Optional receiver ID for direct sending

  const GiftSheet({super.key, this.receiverId});

  @override
  ConsumerState<GiftSheet> createState() => _GiftSheetState();
}

class _GiftSheetState extends ConsumerState<GiftSheet> {
  final Logger _logger = Logger();

  final Set<int> _selectedReceiverIds = {}; // Multi-select for seated users
  GiftSendScope _sendScope = GiftSendScope.wholeSeat;
  String _selectedType = '1';
  final Map<int, bool> _sendingStates = {};
  RoomGift? _selectedGift;
  RoomGiftCategory? _selectedCategory;
  RoomGiftSubcategory? _selectedSubcategory;
  bool _hasAutoSelected = false;
  final Map<int, List<RoomGiftSubcategory>> _subcategoriesCache = {};
  final Map<int, List<RoomGift>> _giftsCache = {};

  // Combo tracking is now handled by room socket provider

  @override
  void initState() {
    super.initState();
    // Refresh config to ensure we have latest giftCombos from API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(configControllerProvider.notifier).refreshConfig();
      final user = ref.read(localUserProvider).value;
      if (user != null) {
        ref.read(walletControllerProvider.notifier).refreshFromLocal(user.id);
      }
    });
  }

  /// Load subcategories. Default to "All" so gifts without subcategory are visible.
  void _loadAndSelectFirstSubcategory(RoomGiftCategory category) {
    // Check cache first
    if (_subcategoriesCache.containsKey(category.id)) {
      // Keep _selectedSubcategory = null (All) so all gifts in category show
      return;
    }

    // Fetch and cache immediately. Default to "All" (null) - no auto-select subcategory
    final repository = RoomGiftRepository();
    repository.getSubcategoriesForCategory(category.id).then((subcategories) {
      if (mounted && _selectedCategory?.id == category.id) {
        _subcategoriesCache[category.id] = subcategories;
        setState(() {});
      }
    });
  }

  /// Auto-select first category. Default to "All" (no subcategory) so all gifts show.
  void _selectFirstCategoryAndSubcategory(RoomGiftState roomGiftState) {
    if (roomGiftState.categories.isEmpty) return;

    final firstCategory = roomGiftState.categories.first;

    // Check if subcategories are already loaded in the state
    final existingSubcategories = roomGiftState.subcategories
        .where((sub) => sub.categoryId == firstCategory.id)
        .toList();

    if (existingSubcategories.isNotEmpty) {
      _subcategoriesCache[firstCategory.id] = existingSubcategories;
      setState(() {
        _selectedCategory = firstCategory;
        _selectedSubcategory =
            null; // "All" - shows all gifts including those without subcategory
      });
    } else {
      final repository = RoomGiftRepository();
      repository
          .getSubcategoriesForCategory(firstCategory.id)
          .then((subcategories) {
            if (mounted) {
              _subcategoriesCache[firstCategory.id] = subcategories;
              setState(() {
                _selectedCategory = firstCategory;
                _selectedSubcategory = null; // "All" by default
              });
            }
          })
          .catchError((error) {
            if (mounted) {
              setState(() {
                _selectedCategory = firstCategory;
              });
            }
          });
    }
  }

  @override
  Widget build(BuildContext context) {
    final roomSocketState = ref.watch(roomSocketProvider);
    final roomState = roomSocketState.roomState;
    final hostId = roomState.room?.hostId;
    final roomGiftState = ref.watch(roomGiftControllerProvider);

    // Load room gift data if not loaded
    if (roomGiftState.status == RoomGiftStatus.initial) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(roomGiftControllerProvider.notifier).loadRoomGiftData();
      });
    }

    // Auto-select first category and first subcategory when data is loaded
    if (roomGiftState.status == RoomGiftStatus.loaded &&
        !_hasAutoSelected &&
        roomGiftState.categories.isNotEmpty &&
        _selectedCategory == null) {
      _hasAutoSelected = true;
      // Select immediately without postFrameCallback
      _selectFirstCategoryAndSubcategory(roomGiftState);
    }

    final membersOnSeats = roomState.getMembersOnSeats();

    final hasRecipient =
        widget.receiverId != null ||
        (_sendScope == GiftSendScope.allRoom && hostId != null) ||
        (_sendScope == GiftSendScope.wholeSeat &&
            _selectedReceiverIds.isNotEmpty);
    final canShowFab =
        hasRecipient &&
        _selectedGift != null &&
        !(_sendingStates[_selectedGift!.id] ?? false);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        color: AppColor.bottomNavDarkBg,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Top row: mic users + dropdown (Whole seat / All room)
            _buildTopRow(context, membersOnSeats: membersOnSeats),
            // Divider
            Divider(
              height: 1,
              color: Colors.grey.shade700.withValues(alpha: 0.5),
            ),
            // Categories section
            _buildCategoriesSection(context, roomGiftState),
            // Subcategories section (if category selected)
            if (_selectedCategory != null)
              _buildSubcategoriesSection(context, roomGiftState),
            // Gifts grid
            Expanded(
              child: Container(
                color: Colors.white,
                child: _buildGiftsGrid(context, roomGiftState, hostId),
              ),
            ),
          ],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Consumer(
        builder: (context, ref, _) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsetsGeometry.only(
                  top: AppSpacing.xs,
                  bottom: AppSpacing.xs,
                  right: AppSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: AppColor.white.withValues(alpha: 0.8),
                ),
                width: double.infinity,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildBottomBalance(context),
                    Container(
                      width: 80,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColor.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.grey.shade300.withValues(alpha: 0.5),
                        ),
                      ),
                      child: Builder(
                        builder: (context) {
                          final giftCombos = ref.watch(giftCombosProvider);
                          final List<Map<String, String>> comboItems = [
                            {'value': '1', 'label': '1'},
                          ];
                          final apiCombos = giftCombos
                              .where((c) => c.comboCount != 1 && c.isActive)
                              .toList();
                          comboItems.addAll(
                            apiCombos.map(
                              (combo) => {
                                'value': combo.comboCount.toString(),
                                'label': combo.comboCount.toString(),
                              },
                            ),
                          );
                          final validValues = comboItems
                              .map((item) => item['value']!)
                              .toList();
                          if (!validValues.contains(_selectedType)) {
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted) setState(() => _selectedType = '1');
                            });
                          }
                          return DropdownButtonHideUnderline(
                            child: DropdownButton<String>(
                              value: _selectedType,
                              isDense: true,
                              icon: Icon(
                                Icons.arrow_drop_down,
                                color: AppColor.primary,
                              ),
                              items: comboItems
                                  .map(
                                    (item) => DropdownMenuItem<String>(
                                      value: item['value'],
                                      child: AppText(
                                        item['label']!,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black,
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (String? value) {
                                if (value != null)
                                  setState(() => _selectedType = value);
                              },
                            ),
                          );
                        },
                      ),
                    ),
                    SizedBox(width: AppSpacing.sm),
                    Expanded(
                      flex: 1,
                      child: AppButton(
                        height: 40,
                        text: 'Send Gift',
                        isEnabled: canShowFab,
                        onPressed: () {
                          if (_selectedGift == null) return;
                          _sendGiftFromStore(context, _selectedGift!, hostId);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  bool _isAllSeatedSelected(List<RoomMember> membersOnSeats) {
    if (membersOnSeats.isEmpty) return false;
    return membersOnSeats.every(
      (m) => _selectedReceiverIds.contains(m.userId),
    );
  }

  void _toggleSelectAllSeated(List<RoomMember> membersOnSeats) {
    setState(() {
      if (_isAllSeatedSelected(membersOnSeats)) {
        _selectedReceiverIds.clear();
      } else {
        _selectedReceiverIds
          ..clear()
          ..addAll(membersOnSeats.map((m) => m.userId));
      }
    });
  }

  Widget _buildAllSeatChip({required List<RoomMember> membersOnSeats}) {
    final isAllSelected = _isAllSeatedSelected(membersOnSeats);
    return GestureDetector(
      onTap: membersOnSeats.isEmpty
          ? null
          : () => _toggleSelectAllSeated(membersOnSeats),
      child: Container(
        margin: const EdgeInsets.only(right: AppSpacing.sm),
        child: Stack(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isAllSelected
                    ? AppColor.primary.withValues(alpha: 0.15)
                    : Colors.grey.shade100,
                border: Border.all(
                  color: isAllSelected
                      ? AppColor.primary
                      : Colors.grey.shade300,
                  width: isAllSelected ? 3 : 1,
                ),
              ),
              child: AppText(
                'All',
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isAllSelected ? AppColor.primary : Colors.black87,
              ),
            ),
            if (isAllSelected)
              Positioned(
                right: 0,
                bottom: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: AppColor.primary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, size: 12, color: Colors.white),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopRow(
    BuildContext context, {
    required List<RoomMember> membersOnSeats,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColor.white,
        border: Border(
          bottom: BorderSide(
            color: Colors.grey.shade200.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // "All" selects every seated user; seats start unselected.
                  _buildAllSeatChip(membersOnSeats: membersOnSeats),
                  for (final member in membersOnSeats)
                    GestureDetector(
                      onTap: () {
                        setState(() {
                          if (_selectedReceiverIds.contains(member.userId)) {
                            _selectedReceiverIds.remove(member.userId);
                          } else {
                            _selectedReceiverIds.add(member.userId);
                          }
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: AppSpacing.sm),
                        child: Stack(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color:
                                      _selectedReceiverIds.contains(
                                        member.userId,
                                      )
                                      ? AppColor.primary
                                      : Colors.grey.shade300,
                                  width:
                                      _selectedReceiverIds.contains(
                                        member.userId,
                                      )
                                      ? 3
                                      : 1,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipOval(
                                child: CachedImage(
                                  imageUrl: member.avatarUrl ?? '',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            if (_selectedReceiverIds.contains(member.userId))
                              Positioned(
                                right: 0,
                                bottom: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(2),
                                  decoration: const BoxDecoration(
                                    color: AppColor.primary,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.check,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  if (membersOnSeats.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.xs,
                      ),
                      child: AppText(
                        'No one on mic',
                        style: TextStyles.caption(
                          context,
                        ).copyWith(color: Colors.grey),
                      ),
                    ),
                ],
              ),
            ),
          ),

          SizedBox(width: AppSpacing.sm),
          // Container(
          //   width: 110,
          //   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          //   decoration: BoxDecoration(
          //     color: AppColor.white.withValues(alpha: 0.7),
          //     borderRadius: BorderRadius.circular(8),
          //     border: Border.all(
          //       color: Colors.grey.shade300.withValues(alpha: 0.5),
          //     ),
          //   ),
          //   child: DropdownButtonHideUnderline(
          //     child: DropdownButton<GiftSendScope>(
          //       value: _sendScope,
          //       isDense: true,
          //       icon: Icon(Icons.arrow_drop_down, color: AppColor.primary),
          //       items: const [
          //         DropdownMenuItem(
          //           value: GiftSendScope.wholeSeat,
          //           child: AppText(
          //             'Whole seat',
          //             fontSize: 12,
          //             fontWeight: FontWeight.w600,
          //             color: Colors.black,
          //           ),
          //         ),
          //         DropdownMenuItem(
          //           value: GiftSendScope.allRoom,
          //           child: AppText(
          //             'All room',
          //             fontSize: 12,
          //             fontWeight: FontWeight.w600,
          //             color: Colors.black,
          //           ),
          //         ),
          //       ],
          //       onChanged: (GiftSendScope? value) {
          //         if (value != null) {
          //           setState(() {
          //             _sendScope = value;
          //             // Never auto-select seats — user picks All or individuals.
          //             _selectedReceiverIds.clear();
          //           });
          //         }
          //       },
          //     ),
          //   ),
          // ),
       
        ],
      ),
    );
  }

  Widget _buildCategoriesSection(
    BuildContext context,
    RoomGiftState roomGiftState,
  ) {
    final categories = roomGiftState.categories;

    if (categories.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      height: 50,
      color: Colors.white,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = _selectedCategory?.id == category.id;
          return GestureDetector(
            onTap: () {
              if (isSelected) {
                // Deselect category
                setState(() {
                  _selectedCategory = null;
                  _selectedSubcategory = null;
                  _selectedGift = null;
                });
              } else {
                // Select category
                setState(() {
                  _selectedCategory = category;
                  _selectedSubcategory = null;
                  _selectedGift = null;
                });
                // Load subcategories and auto-select first one
                _loadAndSelectFirstSubcategory(category);
              }
            },
            child: Container(
              margin: const EdgeInsets.only(right: AppSpacing.sm),
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              decoration: BoxDecoration(
                color: isSelected ? AppColor.primary : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isSelected ? AppColor.primary : Colors.grey.shade600,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppText(
                    category.name,
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.white,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Cache key for category-level gifts (no subcategory). Use negative categoryId.
  static int _categoryCacheKey(int categoryId) => -categoryId;

  Widget _buildSubcategoriesSection(
    BuildContext context,
    RoomGiftState roomGiftState,
  ) {
    if (_selectedCategory == null) return const SizedBox.shrink();

    // Use cached subcategories if available
    final subcategories = _subcategoriesCache[_selectedCategory!.id] ?? [];
    // Show section even when empty - we'll show "All" only when subcategories exist
    if (subcategories.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        itemCount: subcategories.length + 1, // +1 for "All" option
        itemBuilder: (context, index) {
          if (index == 0) {
            // "All" option - shows all gifts in category (including those without subcategory)
            final isAllSelected = _selectedSubcategory == null;
            return GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSubcategory = null;
                  _selectedGift = null;
                });
              },
              child: Container(
                margin: const EdgeInsets.only(right: AppSpacing.sm),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: isAllSelected
                      ? AppColor.primary.withValues(alpha: 0.3)
                      : Colors.grey.shade800,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isAllSelected
                        ? AppColor.primary
                        : Colors.grey.shade600,
                    width: isAllSelected ? 2 : 1,
                  ),
                ),
                child: Center(
                  child: AppText(
                    'All',
                    style: TextStyles.caption(context).copyWith(
                      color: Colors.white,
                      fontWeight: isAllSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
            );
          }
          final subcategory = subcategories[index - 1];
          final isSelected = _selectedSubcategory?.id == subcategory.id;
          return GestureDetector(
            onTap: () {
              setState(() {
                _selectedSubcategory = isSelected ? null : subcategory;
                _selectedGift = null;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: AppSpacing.sm),
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColor.primary.withValues(alpha: 0.3)
                    : Colors.grey.shade800,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(
                  color: isSelected ? AppColor.primary : Colors.grey.shade600,
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Center(
                child: AppText(
                  subcategory.name,
                  style: TextStyles.caption(context).copyWith(
                    color: Colors.white,
                    fontWeight: isSelected
                        ? FontWeight.bold
                        : FontWeight.normal,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGiftsGrid(
    BuildContext context,
    RoomGiftState roomGiftState,
    int? hostId,
  ) {
    if (_selectedCategory == null) {
      return const SizedBox.shrink();
    }

    final categoryId = _selectedCategory!.id;
    final subcategories = _subcategoriesCache[categoryId] ?? [];
    final showByCategory =
        subcategories.isEmpty || _selectedSubcategory == null;

    List<RoomGift> gifts;
    if (showByCategory) {
      // Show all gifts in category (includes gifts without subcategory)
      final cacheKey = _categoryCacheKey(categoryId);
      gifts = _giftsCache[cacheKey] ?? [];

      if (gifts.isEmpty) {
        gifts = roomGiftState.gifts
            .where((gift) => gift.categoryId == categoryId)
            .toList();
      }

      if (!_giftsCache.containsKey(cacheKey)) {
        final repository = RoomGiftRepository();
        repository.getRoomGiftsForCategory(categoryId).then((loadedGifts) {
          if (mounted &&
              _selectedCategory?.id == categoryId &&
              (subcategories.isEmpty || _selectedSubcategory == null)) {
            setState(() {
              _giftsCache[cacheKey] = loadedGifts;
            });
          }
        });
      }
    } else {
      // Show gifts by subcategory
      gifts = _giftsCache[_selectedSubcategory!.id] ?? [];

      if (gifts.isEmpty) {
        gifts = roomGiftState.gifts
            .where((gift) => gift.subcategoryId == _selectedSubcategory!.id)
            .toList();
      }

      if (!_giftsCache.containsKey(_selectedSubcategory!.id)) {
        final repository = RoomGiftRepository();
        repository.getRoomGiftsForSubcategory(_selectedSubcategory!.id).then((
          loadedGifts,
        ) {
          final currentSubcategoryId = _selectedSubcategory?.id;
          if (mounted &&
              currentSubcategoryId != null &&
              currentSubcategoryId == _selectedSubcategory?.id) {
            setState(() {
              _giftsCache[currentSubcategoryId] = loadedGifts;
            });
          }
        });
      }
    }

    if (gifts.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: AppText(
            'No gifts available for this category',
            style: TextStyles.body1(context),
          ),
        ),
      );
    }

    return GridView.builder(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        top: AppSpacing.sm,
        bottom: AppSpacing.bottomPad(context) + 50, // space for FAB
      ),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        crossAxisSpacing: AppSpacing.sm,
        mainAxisSpacing: AppSpacing.sm,
        childAspectRatio: 0.9,
      ),
      itemCount: gifts.length,
      itemBuilder: (context, index) {
        final gift = gifts[index];
        final isSelected = _selectedGift?.id == gift.id;
        return _StoreGiftTile(
          gift: gift,
          receiverId: widget.receiverId,
          selectedReceiverIds: _selectedReceiverIds,
          sendScope: _sendScope,
          hostId: hostId,
          isSelected: isSelected,
          isSending: _sendingStates[gift.id] ?? false,
          onSelect: () {
            setState(() {
              if (_selectedGift?.id == gift.id) {
                _selectedGift = null;
              } else {
                _selectedGift = gift;
              }
            });
          },
        );
      },
    );
  }

  Widget _buildBottomBalance(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final gold = wallet?.gold ?? 0;
    return Expanded(
      flex: 2,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
        child: Row(
          children: [
            Image.asset(
              Graphics.diamondIcon,
              width: AspectSize.scale(context, 22),
              height: AspectSize.scale(context, 22),
            ),
            const SizedBox(width: 6),
            AppText(
              '$gold',
              style: TextStyles.body1(context).copyWith(
                fontWeight: FontWeight.w600,
                color: const Color(0xFFFFD700),
              ),
            ),
            const SizedBox(width: 4),
            AppText(
              'available',
              style: TextStyles.caption(
                context,
              ).copyWith(color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _sendGiftFromStore(
    BuildContext context,
    RoomGift gift,
    int? hostId,
  ) async {
    List<int> receiverIds;
    if (widget.receiverId != null) {
      receiverIds = [widget.receiverId!];
    } else if (_sendScope == GiftSendScope.allRoom) {
      if (hostId == null) {
        showErrorMessage(context, 'Unable to send to room.');
        return;
      }
      receiverIds = [hostId];
    } else {
      if (_selectedReceiverIds.isEmpty) {
        showInfoMessage(context, 'Please select at least one user');
        return;
      }
      receiverIds = _selectedReceiverIds.toList();
    }

    final sendCount = int.tryParse(_selectedType) ?? 1;

    await _sendGifts(context, gift, receiverIds, sendCount);
  }

  /// Gift sheet: send N gifts to M receivers, coins cut = (coinValue × N) × M. Each gift costs coinValue, N times per receiver. Combo btn room me alag.
  Future<void> _sendGifts(
    BuildContext context,
    RoomGift gift,
    List<int> receiverIds,
    int sendCount,
  ) async {
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      showErrorMessage(context, 'Please login to send a gift.');
      return;
    }

    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;
    // Cost per gift: 50 per combo item
    final costPerGift = gift.coinValue;
    final totalCost = costPerGift * sendCount * receiverIds.length;

    if (currentGold < totalCost) {
      final wantPurchase = await context.showIOSConfirmationDialog(
        title: 'Insufficient gold',
        message:
            'You need $totalCost gold ($sendCount × ${gift.coinValue} × ${receiverIds.length}) but you have $currentGold. Purchase gold to continue.',
        confirmText: 'Purchase gold',
        cancelText: 'Cancel',
        onCancel: () => Navigator.of(context).pop(false),
      );
      if (!mounted) return;
      if (wantPurchase == true) {
        context.push(RoutePath.diamondGoldScreen, extra: 0);
      }
      return;
    }

    // Single deduction - totalCost in one call (no 1-by-1 loop)
    final ok = await ref
        .read(walletControllerProvider.notifier)
        .deductGold(user.id, totalCost);
    if (!ok) {
      showErrorMessage(context, 'Coins deduct nahi hue. Try again.');
      return;
    }

    if (_selectedGift?.id == gift.id) {
      setState(() => _selectedGift = null);
    }

    final navContext = Navigator.of(context).context;

    // Throw animation for all gifts - fly to recipient seats.
    ref
        .read(luckyGiftAnimationProvider.notifier)
        .setAnimation(
          LuckyGiftAnimationData(
            giftImageUrl: gift.animation.isNotEmpty
                ? gift.animation
                : gift.thumbnailImage,
            receiverIds: receiverIds,
            count: sendCount,
            toRoomCenter: false,
          ),
        );
    context.pop();

    // showInfoMessage(
    //   navContext,
    //   sendCount == 1 ? 'Sending gift...' : 'Sending $sendCount gifts...',
    // );

    try {
      await ref
          .read(roomSocketProvider.notifier)
          .sendComboGifts(
            giftId: gift.id,
            receiverIds: receiverIds,
            comboCount: sendCount,
            categoryId: gift.categoryId,
            isLucky: gift.isLucky,
          );

      // if (navContext.mounted) {
      //   showSuccessMessage(
      //     navContext,
      //     sendCount == 1
      //         ? 'Gift sent successfully!'
      //         : '$sendCount gifts sent successfully!',
      //   );
      // }
    } catch (e) {
      _logger.e('Failed to send gift: $e');
      // Send fail - refund
      await ref
          .read(walletControllerProvider.notifier)
          .addGold(user.id, totalCost);
      if (navContext.mounted) {
        showErrorMessage(navContext, 'Failed to send gift. Coins refunded.');
      }
    }
  }
}

/// Voice party screen se combo btn tap - reusable handler (5 sec ke baad hide)
/// effectiveComboCount: jitni bar tap, utna add - multiple taps accumulate
Future<void> handleComboButtonTap(
  BuildContext context,
  WidgetRef ref, {
  bool closeSheetIfOpen = false,
  int? effectiveComboCount,
}) async {
  final roomState = ref.read(roomSocketProvider);
  final giftId = roomState.lastComboGiftId;
  final receiverIds = roomState.lastComboReceiverIds;
  final comboType = effectiveComboCount ?? roomState.lastComboType;
  if (giftId == null ||
      receiverIds == null ||
      receiverIds.isEmpty ||
      comboType == null ||
      comboType < 1)
    return;

  final user = ref.read(localUserProvider).value;
  if (user == null) return;

  final wallet = ref.read(walletProvider);
  final currentGold = wallet?.gold ?? 0;

  RoomGift? roomGift;
  final cachedGifts = ref.read(roomGiftControllerProvider).gifts;
  for (final rg in cachedGifts) {
    if (rg.id == giftId) {
      roomGift = rg;
      break;
    }
  }
  if (roomGift == null) {
    final comboGift = roomState.comboTapGift;
    if (comboGift != null && comboGift.id == giftId) {
      roomGift = RoomGift(
        id: comboGift.id,
        categoryId: comboGift.categoryId,
        subcategoryId: comboGift.subcategoryId,
        name: comboGift.name,
        icon: comboGift.icon,
        thumbnailImage: comboGift.thumbnailImage,
        animation: comboGift.animation,
        coinValue: comboGift.coinValue,
        status: comboGift.status,
        createdAt: comboGift.createdAt,
      );
    }
  }
  if (roomGift == null) {
    final roomGifts = await RoomGiftRepository().getRoomGifts();
    for (final rg in roomGifts) {
      if (rg.id == giftId) {
        roomGift = rg;
        break;
      }
    }
  }
  if (roomGift == null) return;

  // Cost per gift: coinValue per combo item
  final costPerGift = roomGift.coinValue;
  final totalCost = costPerGift * comboType * receiverIds.length;
  if (currentGold < totalCost) {
    final wantPurchase = await context.showIOSConfirmationDialog(
      title: 'Insufficient gold',
      message:
          'You need $totalCost gold ($comboType × ${roomGift.coinValue} × ${receiverIds.length}) but you have $currentGold.',
      confirmText: 'Purchase gold',
      cancelText: 'Cancel',
      onCancel: () => Navigator.of(context).pop(false),
    );
    if (!context.mounted) return;
    if (wantPurchase == true) {
      context.push(RoutePath.diamondGoldScreen, extra: 0);
    }
    return;
  }

  // Single deduction - totalCost in one call (no 1-by-1 loop)
  final ok = await ref
      .read(walletControllerProvider.notifier)
      .deductGold(user.id, totalCost);
  if (!ok) {
    showErrorMessage(context, 'Coins deduct nahi hue. Try again.');
    return;
  }

  final navContext = context;
  if (closeSheetIfOpen && Navigator.of(context).canPop()) {
    Navigator.of(context).pop();
  }

  // Combo tap: throw animation - hamesha seat position par (lucky gift jaisa).
  ref
      .read(luckyGiftAnimationProvider.notifier)
      .setAnimation(
        LuckyGiftAnimationData(
          giftImageUrl: roomGift.animation.isNotEmpty
              ? roomGift.animation
              : roomGift.thumbnailImage,
          receiverIds: receiverIds,
          count: comboType,
          toRoomCenter: false,
        ),
      );

  // showInfoMessage(
  //   navContext,
  //   'Sending $comboType × ${roomGift.name}...',
  // );

  try {
    await ref
        .read(roomSocketProvider.notifier)
        .sendComboGifts(
          giftId: giftId,
          receiverIds: receiverIds,
          comboCount: comboType,
          fromComboTap: true,
          categoryId: roomGift.categoryId,
          isLucky: roomGift.isLucky,
        );
    // if (navContext.mounted) {
    //   showSuccessMessage(
    //     navContext,
    //     comboType == 1 ? 'Combo sent!' : '$comboType gifts sent!',
    //   );
    // }
  } catch (e) {
    await ref
        .read(walletControllerProvider.notifier)
        .addGold(user.id, totalCost);
    if (navContext.mounted) {
      showErrorMessage(navContext, 'Failed to send combo. Coins refunded.');
    }
  }
}

class _StoreGiftTile extends ConsumerWidget {
  final RoomGift gift;
  final int? receiverId;
  final Set<int> selectedReceiverIds;
  final GiftSendScope sendScope;
  final int? hostId;
  final bool isSelected;
  final bool isSending;
  final VoidCallback onSelect;

  const _StoreGiftTile({
    required this.gift,
    this.receiverId,
    required this.selectedReceiverIds,
    required this.sendScope,
    this.hostId,
    required this.isSelected,
    required this.isSending,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isRoomTheme = gift.categoryId == 8; // Keep same logic for room theme
    final hasRecipient =
        receiverId != null ||
        (sendScope == GiftSendScope.allRoom && hostId != null) ||
        (sendScope == GiftSendScope.wholeSeat &&
            selectedReceiverIds.isNotEmpty);

    return GestureDetector(
      onTap: hasRecipient && !isSending ? onSelect : null,
      child: Opacity(
        opacity: hasRecipient && !isSending ? 1 : 0.7,
        child: Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            border: Border.all(
              color: isSelected ? AppColor.primary : Colors.grey.shade400,
              width: isSelected ? 2 : 1,
            ),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Stack(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 3,
                    child: gift.thumbnailImage.isNotEmpty
                        ? CachedImage(
                            imageUrl: gift.thumbnailImage,
                            fit: isRoomTheme ? BoxFit.fill : BoxFit.cover,
                            borderRadius: BorderRadius.circular(5),
                            placeholder: Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                            errorWidget: Container(
                              color: Colors.grey.shade200,
                              child: const Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                              ),
                            ),
                          )
                        : Container(
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(
                                Icons.image_not_supported,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                  ),
                  Expanded(
                    flex: 3,
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          AppText(
                            gift.name,
                            style: TextStyles.caption(
                              context,
                            ).copyWith(fontWeight: FontWeight.w500),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          // const SizedBox(height: AppSpacing.xs),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                Graphics.diamondIcon,
                                width: AspectSize.scale(context, 14),
                              ),
                              AppSpacing.sizedBoxXs,
                              // const SizedBox(width: 1),
                              SizedBox(
                                width: ScreenSize.width * 0.11,
                                child: AppText(
                                  overflow: TextOverflow.ellipsis,
                                  maxLines: 1,
                                  '${gift.coinValue}',
                                  style: TextStyles.caption2(context).copyWith(
                                    color: const Color(0xFFFFD700),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (isSending)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
