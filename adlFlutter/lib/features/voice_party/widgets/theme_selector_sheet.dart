import 'dart:ui';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/assets_const.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:grandMastii/core/localization/extensions/translation_extension.dart';
import 'package:grandMastii/core/localization/models/translation_keys.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/features/party/repository/party_repository.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_state.dart';
import 'package:grandMastii/features/store/providers/store_provider.dart';
import 'package:grandMastii/features/voice_party/providers/room_socket_provider.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart' as cached;
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:grandMastii/shared/widgets/confirmation_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../core/theme/back_ground_theme.dart';

/// Extended room theme model to include store information
class _StoreRoomTheme {
  final int id;
  final String name;
  final String image;
  final int unlockLevel;
  final int status;
  final int coinValue;
  final bool isFromStore;

  const _StoreRoomTheme({
    required this.id,
    required this.name,
    required this.image,
    required this.unlockLevel,
    required this.status,
    required this.coinValue,
    required this.isFromStore,
  });
}

/// Theme selector sheet showing available room themes from config and store
class ThemeSelectorSheet extends ConsumerStatefulWidget {
  const ThemeSelectorSheet({super.key, this.isFree});

  final bool?
  isFree; // null means show both, true means free only, false means paid only

  @override
  ConsumerState<ThemeSelectorSheet> createState() => _ThemeSelectorSheetState();
}

class _ThemeSelectorSheetState extends ConsumerState<ThemeSelectorSheet> {
  static const int _customThemeCost = 1000; // Cost in coins
  bool _isPurchasing = false;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _loadWallet();
  }

  Future<void> _loadWallet() async {
    final user = ref.read(localUserProvider).value;
    if (user != null) {
      final walletState = ref.read(walletControllerProvider);
      if (walletState.status == WalletStatus.initial) {
        await ref.read(walletControllerProvider.notifier).loadWallet(user.id);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final configThemes = ref.watch(roomThemesProvider);
    final storeGifts = ref.watch(storeGiftsProvider);

    // Get room themes from store (categoryId == 8)
    // Store themes are gifts with categoryId == 8
    final storeThemes = storeGifts
        .where((gift) => gift.categoryId == 8 && gift.status == 1)
        .map(
          (gift) => _StoreRoomTheme(
            id: gift.id,
            name: gift.name,
            image: gift.thumbnailImage.isNotEmpty
                ? gift.thumbnailImage
                : gift.icon,
            unlockLevel: gift.coinValue > 0
                ? 1
                : 0, // If coinValue > 0, it's paid
            status: gift.status,
            coinValue: gift.coinValue, // Store coin value for display
            isFromStore: true, // Mark as store theme
          ),
        )
        .toList();

    // Convert config themes to same format
    final configThemesFormatted = configThemes
        .map(
          (theme) => _StoreRoomTheme(
            id: theme.id,
            name: theme.name,
            image: theme.image,
            unlockLevel: theme.unlockLevel,
            status: theme.status,
            coinValue: 0,
            isFromStore: false,
          ),
        )
        .toList();

    // Combine config themes and store themes
    final allThemes = [...configThemesFormatted, ...storeThemes];

    // Filter themes based on free/paid if specified
    final filteredThemes = widget.isFree == null
        ? allThemes
        : widget.isFree == true
        ? allThemes.where((theme) => theme.unlockLevel == 0).toList()
        : allThemes.where((theme) => theme.unlockLevel > 0).toList();

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: AppImageBackground(
          child: Container(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.3),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(25)),
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag handle
              Container(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText(
                          widget.isFree == null
                              ? TranslationKeys.voicePartyRoomThemes.tr(ref)
                              : widget.isFree == true
                                  ? TranslationKeys.voicePartyFreeThemes.tr(ref)
                                  : TranslationKeys.voicePartyPaidThemes.tr(ref),
                          style: TextStyles.heading4(context).copyWith(
                            color: AppColor.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              color: AppColor.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    // Coins display in header
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.xs),
                        child: _buildCoinsDisplay(context),
                      ),
                    ),
                  ],
                ),
              ),
              AppSpacing.sizedBoxMd,
              // Themes grid
              Flexible(
                child: filteredThemes.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.xl),
                          child: AppText(
                            TranslationKeys.voicePartyNoThemesAvailable.tr(
                              ref,
                              args: [
                                widget.isFree == null
                                    ? ''
                                    : widget.isFree == true
                                        ? 'free'
                                        : 'paid'
                              ],
                            ),
                            style: TextStyles.body(context).copyWith(
                              color: AppColor.white.withValues(alpha: 0.7),
                            ),
                          ),
                        ),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: AppSpacing.sm,
                              mainAxisSpacing: AppSpacing.sm,
                              childAspectRatio: 0.75,
                            ),
                        itemCount: filteredThemes.length + 1, // +1 for custom box
                        itemBuilder: (context, index) {
                          // First item is the custom box
                          if (index == 0) {
                            return _buildCustomThemeBox(context);
                          }
                          // Other items are themes (index - 1 because we added custom box at 0)
                          final theme = filteredThemes[index - 1];
                          return _buildThemeItem(context, theme);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    ),
    );
  }

  Widget _buildCoinsDisplay(BuildContext context) {
    final wallet = ref.watch(walletProvider);
    final gold = wallet?.gold ?? 0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          Graphics.goldCoinIcon,
          width: 18,
          height: 18,
        ),
        const SizedBox(width: 6),
        AppText(
          '$gold',
          style: TextStyles.body1(context).copyWith(
            fontWeight: FontWeight.w600,
            color: AppColor.primary,
            fontSize: 14,
          ),
        ),
        const SizedBox(width: 4),
        AppText(
          'available',
          style: TextStyles.caption(context).copyWith(
            color: AppColor.white.withValues(alpha: 0.7),
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildCustomThemeBox(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showImageSourceDialog(context),
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.1),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Custom box image area
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.2),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(15),
                    ),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.add,
                      color: Colors.grey.withValues(alpha: 0.7),
                      size: 48,
                    ),
                  ),
                ),
              ),
              // Label
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: AppText(
                  'Customize room background',
                  style: TextStyles.body(context).copyWith(
                    color: Colors.grey.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  void _showImageSourceDialog(BuildContext context) {
    // Store parent context before showing dialog
    final parentContext = context;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) => InsetBottomSheetOverlay(
        widget: [
          AppText(
            'Select Image Source',
            style: TextStyles.heading4(dialogContext),
          ),
          AppSpacing.sizedBoxMd,
          ListTile(
            leading: Icon(Icons.photo_library, color: AppColor.primary),
            title: AppText('Gallery'),
            onTap: () {
              dialogContext.pop();
              if (mounted) {
                _checkCoinsAndPickImage(parentContext, ImageSource.gallery);
              }
            },
          ),
          ListTile(
            leading: Icon(Icons.camera_alt, color: AppColor.primary),
            title: AppText('Camera'),
            onTap: () {
              dialogContext.pop();
              if (mounted) {
                _checkCoinsAndPickImage(parentContext, ImageSource.camera);
              }
            },
          ),
          AppSpacing.sizedBoxMd,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppButton(
              text: 'Cancel',
              isEnabled: true,
              onPressed: () => dialogContext.pop(),
              color: Colors.grey.shade200,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _checkCoinsAndPickImage(
    BuildContext context,
    ImageSource source,
  ) async {
    if (!mounted) return;
    
    final user = ref.read(localUserProvider).value;
    if (user == null) {
      if (mounted) {
        showErrorMessage(context, 'Please login to use custom theme.');
      }
      return;
    }

    final walletState = ref.read(walletControllerProvider);
    if (walletState.status == WalletStatus.initial) {
      await ref.read(walletControllerProvider.notifier).loadWallet(user.id);
    }

    if (!mounted) return;

    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;

    // Show popup if coins are less than required
    if (currentGold < _customThemeCost) {
      if (!mounted) return;
      final wantPurchase = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => IOSConfirmationDialog(
          title: 'Insufficient gold',
          message:
              'You need $_customThemeCost gold but you have $currentGold. Purchase gold to continue.',
          confirmText: 'Purchase gold',
          cancelText: 'Cancel',
          onConfirm: () => Navigator.of(dialogContext).pop(true),
          onCancel: () => Navigator.of(dialogContext).pop(false),
        ),
      );
      if (!mounted) return;
      if (wantPurchase == true && mounted) {
        // Navigate using parent context (from widget build, not dialog context)
        try {
          if (context.mounted) {
            context.push(RoutePath.diamondGoldScreen, extra: 0);
          }
        } catch (e) {
          // If navigation fails, try using root navigator
          if (mounted) {
            final rootNavigator = Navigator.of(context, rootNavigator: true);
            if (rootNavigator.context.mounted) {
              GoRouter.of(rootNavigator.context).push(
                RoutePath.diamondGoldScreen,
                extra: 0,
              );
            }
          }
        }
      }
      return;
    }

    // If user has enough coins, deduct coins first (purchase), then allow image pick
    if (!mounted) return;
    setState(() => _isPurchasing = true);

    try {
      // Deduct coins from wallet (purchase custom theme)
      final currentDiamonds = wallet?.diamonds ?? 0;
      await ref.read(walletControllerProvider.notifier).updateWalletBalance(
            userId: user.id,
            diamonds: currentDiamonds,
            gold: currentGold - _customThemeCost,
          );

      if (!mounted) return;
      setState(() => _isPurchasing = false);

      // After purchase, proceed with image pick
      if (mounted) {
        _pickImage(context, source);
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isPurchasing = false);
        showErrorMessage(context, 'Failed to purchase: ${e.toString()}');
      }
    }
  }

  Future<void> _pickImage(
    BuildContext context,
    ImageSource source,
  ) async {
    try {
      final imagePicker = ImagePicker();
      final image = await imagePicker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (image != null && context.mounted) {
        await _uploadAndSetCustomTheme(context, image.path);
      }
    } catch (e) {
      if (context.mounted) {
        showErrorMessage(context, 'Failed to pick image: ${e.toString()}');
      }
    }
  }

  Future<void> _uploadAndSetCustomTheme(
    BuildContext context,
    String imagePath,
  ) async {
    final roomSocketState = ref.read(roomSocketProvider);
    final room = roomSocketState.roomState.room;
    final user = ref.read(localUserProvider).value;

    if (room == null || user == null) {
      showErrorMessage(context, 'Room or user information not available');
      return;
    }

    setState(() => _isUploading = true);

    try {
      // Upload image to Cloudinary
      final folderPath = 'rooms/${room.id}/profile';
      final uploadedImageUrl = await CloudinaryService.uploadFileWithFolder(
        filePath: imagePath,
        resourceType: 'image',
        folderPath: folderPath,
      );

      if (uploadedImageUrl == null) {
        if (!mounted) return;
        setState(() => _isUploading = false);
        showErrorMessage(context, 'Failed to upload image');
        return;
      }

      // Update room with custom background
      final repository = PartyRepository();
      final response = await repository.updateRoom(
        roomId: room.id,
        userId: user.id,
        title: room.title.isNotEmpty ? room.title : room.roomCode,
        themeId: room.themeId,
        topicId: room.roomTopicId,
        roomImg: uploadedImageUrl,
      );

      if (!mounted) return;

      if (response.isSuccess) {
        showSuccessMessage(context, 'Custom theme applied successfully!');
        Future.microtask(() {
          context.pop(); // Close theme selector
          context.pop(); // Close settings sheet
        });
      } else {
        showErrorMessage(
          context,
          response.error?.message ?? 'Failed to update room theme',
        );
      }
    } catch (e) {
      if (context.mounted) {
        showErrorMessage(context, 'Error: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  Widget _buildThemeItem(
    BuildContext context,
    _StoreRoomTheme theme,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () async {
          // Handle custom theme (id == -1) differently - open gallery/camera
          if (theme.id == -1) {
            // Custom theme - show image source dialog
            _showImageSourceDialog(context);
          } else {
            // Regular theme - use updateTheme
            final roomSocketController = ref.read(roomSocketProvider.notifier);
            roomSocketController.updateTheme(themeId: theme.id);
            Future.microtask(() {
              context.pop();
              context.pop();
            });
          }
        },
        borderRadius: BorderRadius.circular(15),
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white.withValues(alpha: 0.1),
                Colors.white.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.15),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Theme image
              Expanded(
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(15),
                  ),
                  child: theme.image.isNotEmpty
                      ? cached.CachedImage(
                          imageUrl: theme.image,
                          fit: BoxFit.cover,
                          placeholder: Container(
                            color: Colors.grey.withValues(alpha: 0.3),
                            child: Center(
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColor.primary,
                              ),
                            ),
                          ),
                          errorWidget: Container(
                            color: Colors.grey.withValues(alpha: 0.3),
                            child: Icon(
                              Icons.image_not_supported,
                              color: AppColor.white.withValues(alpha: 0.5),
                            ),
                          ),
                        )
                      : Container(
                          color: Colors.grey.withValues(alpha: 0.3),
                          child: Icon(
                            Icons.image,
                            color: AppColor.white.withValues(alpha: 0.5),
                          ),
                        ),
                ),
              ),
              // Theme name and info
              Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      theme.name,
                      style: TextStyles.body(context).copyWith(
                        color: AppColor.white,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (theme.unlockLevel > 0) ...[
                      AppSpacing.sizedBoxXs,
                      Row(
                        children: [
                          if (theme.isFromStore && theme.coinValue > 0)
                            Row(
                              children: [
                                Image.asset(
                                  Graphics.goldCoinIcon,
                                  width: 15,
                                  height: 15,
                                ),
                                AppSpacing.sizedBoxXs,
                                AppText(
                                  '${theme.coinValue}',
                                  style: TextStyles.caption2(context).copyWith(
                                    color: AppColor.white.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                ),
                              ],
                            )
                          else
                            AppText(
                              TranslationKeys.voicePartyLevel.tr(
                                ref,
                                args: [theme.unlockLevel.toString()],
                              ),
                              style: TextStyles.caption2(context).copyWith(
                                color: AppColor.white.withValues(alpha: 0.7),
                              ),
                            ),
                        ],
                      ),
                    ],
                    if (theme.isFromStore) ...[
                      AppSpacing.sizedBoxXs,
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AppColor.primary.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: AppText(
                          TranslationKeys.voicePartyStore.tr(ref),
                          style: TextStyles.caption2(context).copyWith(
                            color: AppColor.primary,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
