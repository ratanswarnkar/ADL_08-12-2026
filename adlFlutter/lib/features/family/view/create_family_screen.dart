import 'dart:io';

import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/cloudinary_service.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/family/models/create_family_request.dart';
import 'package:grandMastii/features/family/providers/create_family_provider.dart';
import 'package:grandMastii/features/family/providers/family_list_provider.dart';
import 'package:grandMastii/features/family/models/update_family_request.dart';
import 'package:grandMastii/features/family/providers/update_family_provider.dart';
import 'package:grandMastii/features/profile/providers/local_user_provider.dart';
import 'package:grandMastii/features/settings/providers/config_provider.dart';
import 'package:grandMastii/features/settings/providers/wallet_provider.dart';
import 'package:grandMastii/shared/widgets/app_app_bar.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/cached_image.dart';
import 'package:grandMastii/shared/widgets/bottom_sheet_layout.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

class CreateFamilyScreen extends ConsumerStatefulWidget {
  const CreateFamilyScreen({super.key, this.existingFamily});

  /// When set, form is pre-filled with existing family data (from Settings).
  /// User can view and edit. New users get empty form.
  final Map<String, dynamic>? existingFamily;

  @override
  ConsumerState<CreateFamilyScreen> createState() => _CreateFamilyScreenState();
}

class _CreateFamilyScreenState extends ConsumerState<CreateFamilyScreen> {
  static const int _kFallbackUserId = 1;
  static const int _kFamilyNameMaxLength = 20;
  static const int _kFamilyTagMaxLength = 10;

  int? _editingFamilyId;
  late TextEditingController _nameController;
  late TextEditingController _tagController;
  late VoidCallback _nameListener;
  late VoidCallback _tagListener;
  XFile? _selectedLogo;
  /// Logo URL when pre-filled from existing family (from Settings).
  String? _initialLogoUrl;
  bool _approvalRequired = true;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingFamily;
    _editingFamilyId = _parseIntOrNull(existing?['id'] ?? existing?['family_id']);
    final initialName = existing != null
        ? (existing['name'] as String? ?? existing['family_name'] as String? ?? '')
        : '';
    final initialTag = existing != null
        ? (existing['description'] as String? ?? existing['tag'] as String? ?? '')
        : '';
    _initialLogoUrl = existing?['logo'] as String?;
    final initialType = existing?['type'] as String?;
    if (initialType == 'public') {
      _approvalRequired = false;
    } else if (initialType == 'private') {
      _approvalRequired = true;
    }
    if (_initialLogoUrl != null && (_initialLogoUrl!.isEmpty)) {
      _initialLogoUrl = null;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userId = ref.read(localUserProvider).value?.id;
      if (userId != null) {
        ref.read(walletControllerProvider.notifier).loadWallet(userId);
      }
    });
    _nameController = TextEditingController(text: initialName);
    _tagController = TextEditingController(text: initialTag);
    _nameListener = () {
      if (_nameController.text.length > _kFamilyNameMaxLength) {
        _nameController.text = _nameController.text.substring(0, _kFamilyNameMaxLength);
        _nameController.selection = TextSelection.fromPosition(
          TextPosition(offset: _nameController.text.length),
        );
      }
      if (mounted) setState(() {});
    };
    _tagListener = () {
      if (_tagController.text.length > _kFamilyTagMaxLength) {
        _tagController.text = _tagController.text.substring(0, _kFamilyTagMaxLength);
        _tagController.selection = TextSelection.fromPosition(
          TextPosition(offset: _tagController.text.length),
        );
      }
      if (mounted) setState(() {});
    };
    _nameController.addListener(_nameListener);
    _tagController.addListener(_tagListener);
  }

  @override
  void dispose() {
    _nameController.removeListener(_nameListener);
    _tagController.removeListener(_tagListener);
    _nameController.dispose();
    _tagController.dispose();
    super.dispose();
  }

  int _resolveUserId() {
    final asyncUser = ref.read(localUserProvider);
    return asyncUser.when(
      data: (user) => user?.id ?? _kFallbackUserId,
      loading: () => _kFallbackUserId,
      error: (_, __) => _kFallbackUserId,
    );
  }

  static int? _parseIntOrNull(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is String) return int.tryParse(value);
    return null;
  }

  Future<void> _showImageSourceDialog() async {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => InsetBottomSheetOverlay(
        widget: [
          AppText('Upload family logo', style: TextStyles.heading4(context)),
          AppSpacing.sizedBoxMd,
          ListTile(
            leading: Icon(Icons.photo_library, color: AppColor.primary),
            title: AppText('Gallery'),
            onTap: () {
              context.pop();
              _pickImage(ImageSource.gallery);
            },
          ),
          ListTile(
            leading: Icon(Icons.camera_alt, color: AppColor.primary),
            title: AppText('Camera'),
            onTap: () {
              context.pop();
              _pickImage(ImageSource.camera);
            },
          ),
          AppSpacing.sizedBoxMd,
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: AppButton(
              text: 'Cancel',
              isEnabled: true,
              onPressed: () => context.pop(),
              color: Colors.grey.shade700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(
        source: source,
        maxWidth: 1200,
        imageQuality: 85,
      );
      if (image != null && mounted) {
        setState(() => _selectedLogo = image);
      }
    } catch (e) {
      if (mounted) {
        showErrorMessage(context, 'Failed to pick image: ${e.toString()}');
      }
    }
  }

  Future<void> _onPrimaryPressed() async {
    if (_editingFamilyId != null) {
      await _updateFamily();
      return;
    }
    final familyCreateCost = ref.read(familyCreateCostProvider);
    final wallet = ref.read(walletProvider);
    final currentGold = wallet?.gold ?? 0;

    if (currentGold < familyCreateCost) {
      showInfoMessage(
        context,
        'Insufficient gold! You need $familyCreateCost gold but you have $currentGold. Please purchase gold first.',
      );
      if (context.mounted) {
        context.push(RoutePath.diamondGoldScreen, extra: 0);
      }
      return;
    }
    await _createFamily();
  }

  Future<void> _createFamily() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showErrorMessage(context, 'Please enter family name');
      return;
    }

    setState(() => _isCreating = true);

    String? logoUrl;
    if (_selectedLogo != null) {
      try {
        final userId = _resolveUserId();
        logoUrl = await CloudinaryService.uploadFileWithFolder(
          filePath: _selectedLogo!.path,
          resourceType: 'image',
          folderPath: 'families/$userId/logo',
        );
        if (logoUrl == null && mounted) {
          setState(() => _isCreating = false);
          showErrorMessage(context, 'Failed to upload logo. Please try again.');
          return;
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isCreating = false);
          showErrorMessage(context, 'Error uploading image: ${e.toString()}');
        }
        return;
      }
    } else if (_initialLogoUrl != null && _initialLogoUrl!.isNotEmpty) {
      logoUrl = _initialLogoUrl;
    }

    final familyType = _approvalRequired ? 'private' : 'public';
    final familyCreateCost = ref.read(familyCreateCostProvider);
    final description = _tagController.text.trim(); // family tag sent as description
    final request = CreateFamilyRequest(
      name: name,
      ownerId: _resolveUserId(),
      logo: logoUrl,
      type: familyType,
      familyCreateCost: familyCreateCost,
      description: description,
    );
    debugPrint('[CreateFamilyScreen] Creating family with type: $familyType (_approvalRequired: $_approvalRequired)');

    final success = await ref.read(createFamilyControllerProvider.notifier).createFamily(request);
    if (!mounted) return;
    setState(() => _isCreating = false);

    if (success) {
      final state = ref.read(createFamilyControllerProvider);
      showSuccessMessage(context, state.successMessage ?? 'Family created successfully');
      ref.read(createFamilyControllerProvider.notifier).reset();
      ref.read(familyListRefreshProvider.notifier).update((s) => s + 1);
      if (context.mounted) context.pop();
    } else {
      final state = ref.read(createFamilyControllerProvider);
      showErrorMessage(context, state.errorMessage ?? 'Failed to create family');
    }
  }

  Future<void> _updateFamily() async {
    final familyId = _editingFamilyId;
    if (familyId == null) {
      showErrorMessage(context, 'Invalid family id');
      return;
    }

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      showErrorMessage(context, 'Please enter family name');
      return;
    }

    setState(() => _isCreating = true);

    String? logoUrl;
    if (_selectedLogo != null) {
      try {
        final userId = _resolveUserId();
        logoUrl = await CloudinaryService.uploadFileWithFolder(
          filePath: _selectedLogo!.path,
          resourceType: 'image',
          folderPath: 'families/$userId/logo',
        );
        if (logoUrl == null && mounted) {
          setState(() => _isCreating = false);
          showErrorMessage(context, 'Failed to upload logo. Please try again.');
          return;
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isCreating = false);
          showErrorMessage(context, 'Error uploading image: ${e.toString()}');
        }
        return;
      }
    } else if (_initialLogoUrl != null && _initialLogoUrl!.isNotEmpty) {
      logoUrl = _initialLogoUrl;
    }

    final familyType = _approvalRequired ? 'private' : 'public';
    final description = _tagController.text.trim();

    final ownerId = _parseIntOrNull(widget.existingFamily?['owner_id']) ?? _resolveUserId();

    final request = UpdateFamilyRequest(
      familyId: familyId,
      ownerId: ownerId,
      name: name,
      logo: logoUrl,
      description: description,
      type: familyType,
    );

    final success =
        await ref.read(updateFamilyControllerProvider.notifier).updateFamily(request);

    if (!mounted) return;
    setState(() => _isCreating = false);

    if (success) {
      final state = ref.read(updateFamilyControllerProvider);
      showSuccessMessage(
        context,
        state.successMessage ?? 'Family updated successfully',
      );
      ref.read(updateFamilyControllerProvider.notifier).reset();
      ref.read(familyListRefreshProvider.notifier).update((s) => s + 1);
      if (context.mounted) {
        context.pop(<String, dynamic>{
          'id': familyId,
          'name': name,
          'logo': logoUrl,
        });
      }
    } else {
      final state = ref.read(updateFamilyControllerProvider);
      showErrorMessage(context, state.errorMessage ?? 'Failed to update family');
    }
  }

  @override
  Widget build(BuildContext context) {
    final hasName = _nameController.text.trim().isNotEmpty;
    final hasLogo = _selectedLogo != null || (_initialLogoUrl != null && _initialLogoUrl!.isNotEmpty);
    final canCreate = hasName && hasLogo && !_isCreating;
    final familyCreateCost = ref.watch(familyCreateCostProvider);
    final isEditing = _editingFamilyId != null;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppAppBar(
        title: isEditing ? 'update' : 'create',
        backgroundColor: Colors.transparent,
        textColor: AppColor.white,
      ),
      body: SizedBox(
        height: ScreenSize.height,
        width: ScreenSize.width,
        child: AppImageBackground(
          child: SingleChildScrollView(
            padding: EdgeInsets.only(
              left: AppSpacing.md,
              right: AppSpacing.md,
              bottom: MediaQuery.of(context).viewInsets.bottom + AppSpacing.xl,
              top: AppSpacing.xl + kToolbarHeight,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Upload family logo
                _buildLogoUploadSection(),
                AppSpacing.sizedBoxLg,

                // Family name
                _buildSectionLabel('Family name'),
                AppSpacing.sizedBoxSm,
                _buildNameInput(),
                // AppSpacing.sizedBoxSm,
                _buildInfoText(
                  '*Family names can only be changed once a month, please consider carefully.',
                ),
                AppSpacing.sizedBoxLg,

                // Family tag
                _buildSectionLabel('Family tag'),
                AppSpacing.sizedBoxSm,
                _buildTagInput(),
                // AppSpacing.sizedBoxSm,
                _buildInfoText(
                  '*It can only be revised once a month, please consider carefully.',
                ),
                AppSpacing.sizedBoxLg,

                // Preview
                _buildSectionLabel('Preview'),
                AppSpacing.sizedBoxSm,
                _buildPreviewSection(),
                AppSpacing.sizedBoxLg,

                // Application settings
                _buildSectionLabel('Application settings'),
                AppSpacing.sizedBoxSm,
                _buildApplicationSettings(),
                AppSpacing.sizedBoxLg,

                // Create button
                AppButton(
                  text: isEditing ? 'update' : 'create',
                  isEnabled: canCreate,
                  isLoading: _isCreating,
                  onPressed: canCreate ? _onPrimaryPressed : null,
                  gradientColors: [
                    Color(0xFFFFE7A3),
                    Color(0xFFFFC857),
                    Color(0xFFFFA000),
                  ],
                  textColor: Colors.black,
                  height: 48,
                  borderRadius: 24,
                  fontWeight: FontWeight.bold,
                ),
                AppSpacing.sizedBoxMd,

                // Cost info
                if (!isEditing)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.monetization_on, color: AppColor.gold, size: 24),
                      SizedBox(width: AppSpacing.xs),
                      AppGradientText(
                        '$familyCreateCost',
                        gradientType: AppGradientType.gold,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ],
                  ),
                AppSpacing.sizedBoxMd,

                // Footer notes
                if (!isEditing) ...[
                  _buildInfoText(
                    'Free creation is available for users with Wealth Level ≥ 30 or VIP Level ≥ 6',
                    fontSize: 12,
                  ),
                  AppSpacing.sizedBoxXs,
                  _buildInfoText(
                    '*After creating a family, if you do not log in for 15 days, the position of family leader will automatically transfer',
                    fontSize: 12,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLogoUploadSection() {
    return GestureDetector(
      onTap: _showImageSourceDialog,
      child: Center(
        child: Container(
          width:ScreenSize.width * 0.32,
          height: ScreenSize.width * 0.32,

          decoration: BoxDecoration(
            color: AppColor.white.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColor.gold,
              width: 2,
            ),
          ),
          child: _selectedLogo != null
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(_selectedLogo!.path),
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: AppSpacing.sm,
                      right: AppSpacing.sm,
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedLogo = null),
                        child: Container(
                          padding: EdgeInsets.all(AppSpacing.xs),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(Icons.close, color: Colors.white, size: 20),
                        ),
                      ),
                    ),
                  ],
                )
              : _initialLogoUrl != null && _initialLogoUrl!.isNotEmpty
                  ? Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: SizedBox.expand(
                            child: CachedImage(
                              imageUrl: _initialLogoUrl!,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        Positioned(
                          top: AppSpacing.sm,
                          right: AppSpacing.sm,
                          child: GestureDetector(
                            onTap: () => setState(() => _initialLogoUrl = null),
                            child: Container(
                              padding: EdgeInsets.all(AppSpacing.xs),
                              decoration: BoxDecoration(
                                color: Colors.red,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.close, color: Colors.white, size: 20),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.add,
                      size: 48,
                      color: AppColor.gold,
                    ),
                    AppSpacing.sizedBoxSm,
                    AppText(
                      'Upload family logo',
                      style: TextStyles.body1(context).copyWith(
                        color: AppColor.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return AppGradientText(
      text,
      gradientType: AppGradientType.whiteGray,
      fontSize: 16,
      fontWeight: FontWeight.bold,
    );
  }

  Widget _buildNameInput() {
    return TextField(
      controller: _nameController,
      style: TextStyles.body1(context).copyWith(color: AppColor.bottomNavDarkBg),
      maxLength: _kFamilyNameMaxLength,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Unfilled',
        hintStyle: TextStyles.body1(context).copyWith(
          color: AppColor.bottomNavDarkBg,
        ),
        counterText: '${_nameController.text.length}/$_kFamilyNameMaxLength',
        counterStyle: TextStyles.caption(context).copyWith(
          color: AppColor.bottomNavDarkBg,
        ),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
    );
  }

  Widget _buildTagInput() {
    return TextField(
      controller: _tagController,
      style: TextStyles.body1(context).copyWith(color: AppColor.bottomNavDarkBg),
      maxLength: _kFamilyTagMaxLength,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Unfilled',
        hintStyle: TextStyles.body1(context).copyWith(
          color: AppColor.bottomNavDarkBg,
        ),
        counterText: '${_tagController.text.length}/$_kFamilyTagMaxLength',
        counterStyle: TextStyles.caption(context).copyWith(
          color: AppColor.bottomNavDarkBg,
        ),
        border: InputBorder.none,
        contentPadding: EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm,
        ),
      ),
    );
  }

  Widget _buildInfoText(String text, {double? fontSize}) {
    return AppText(
      text,
      style: TextStyles.caption(context).copyWith(
        color: AppColor.white.withValues(alpha: 0.7),
        fontSize: fontSize ?? 11,
      ),
    );
  }

  Widget _buildPreviewSection() {
    return Container(
      padding: EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColor.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppColor.white.withValues(alpha: 0.15),
        ),
      ),
      child: Row(
        children: [
          // 1. Circular logo
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColor.gold, width: 2),
              boxShadow: [
                BoxShadow(
                  color: AppColor.gold.withValues(alpha: 0.3),
                  blurRadius: 8,
                ),
              ],
            ),
            child: ClipOval(
              child: _selectedLogo != null
                  ? Image.file(
                      File(_selectedLogo!.path),
                      fit: BoxFit.cover,
                      width: 56,
                      height: 56,
                    )
                  : _initialLogoUrl != null && _initialLogoUrl!.isNotEmpty
                      ? SizedBox(
                          width: 56,
                          height: 56,
                          child: CachedImage(
                            imageUrl: _initialLogoUrl!,
                            fit: BoxFit.cover,
                            width: 56,
                            height: 56,
                          ),
                        )
                      : Container(
                      color: AppColor.white.withValues(alpha: 0.2),
                      child: Icon(
                        Icons.image_outlined,
                        color: AppColor.white,
                        size: 28,
                      ),
                    ),
            ),
          ),
          SizedBox(width: AppSpacing.md),
          // 2. Family name & 3. Family tag
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF1a4d5c),
                        Color(0xFF0d3d4d),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColor.gold.withValues(alpha: 0.6)),
                  ),
                  child: AppText(
                    _nameController.text.trim().isEmpty
                        ? 'Family name'
                        : _nameController.text.trim(),
                    style: TextStyles.body1(context).copyWith(
                      color: AppColor.white,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(height: AppSpacing.sm),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Color(0xFF0d5c4d).withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColor.gold.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.shield_outlined,
                        size: 14,
                        color: AppColor.gold,
                      ),
                      SizedBox(width: 4),
                      AppText(
                        _tagController.text.trim().isEmpty
                            ? 'Family tag'
                            : _tagController.text.trim(),
                        style: TextStyles.caption(context).copyWith(
                          color: AppColor.white,
                          fontSize: 12,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildApplicationSettings() {
    return Container(
      padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Column(
        children: [
          _buildRadioOption(
            value: true,
            label: 'Approval required to join the family',
          ),
          SizedBox(height: AppSpacing.sm),
          _buildRadioOption(
            value: false,
            label: 'No approval required, join the family directly',
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption({
    required bool value,
    required String label,
  }) {
    final isSelected = _approvalRequired == value;
    return GestureDetector(
      onTap: () => setState(() => _approvalRequired = value),
      child: Row(
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isSelected
                  ? Color(0xFF1a5c6d)
                  : Colors.transparent,
              border: Border.all(
                color: isSelected
                    ? AppColor.gold
                    : AppColor.white.withValues(alpha: 0.5),
                width: 2,
              ),
            ),
            child: isSelected
                ? Center(
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color(0xFF2a8a9e),
                      ),
                    ),
                  )
                : null,
          ),
          SizedBox(width: AppSpacing.sm),
          Expanded(
            child: AppText(
              label,
              style: TextStyles.body1(context).copyWith(
                color: AppColor.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
