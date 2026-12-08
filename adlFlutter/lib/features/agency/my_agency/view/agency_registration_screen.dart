import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/app_messaging.dart';
import '../../../../core/utils/app_sizing.dart';
import '../../../../core/utils/app_spacing.dart';
import '../../../../core/utils/app_text_styles.dart';
import '../../../../core/utils/app_validations.dart';
import '../../../../shared/widgets/app_app_bar.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text.dart';
import '../../../../shared/widgets/cached_image.dart';
import '../../../auth/models/user_data.dart';
import '../../../profile/providers/local_user_provider.dart';
import '../providers/agency_registration_provider.dart';
import '../utils/agency_navigation.dart';

class AgencyRegistrationScreen extends ConsumerStatefulWidget {
  const AgencyRegistrationScreen({super.key});

  @override
  ConsumerState<AgencyRegistrationScreen> createState() =>
      _AgencyRegistrationScreenState();
}

class _AgencyRegistrationScreenState
    extends ConsumerState<AgencyRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _agencyNameController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _emailController = TextEditingController();
  final _payModeController = TextEditingController(text: 'bank');

  @override
  void initState() {
    super.initState();
    // Provider is global: clear a previous (e.g. rejected) submission, then
    // seed default pay_mode so form validation can pass once fields are filled.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(agencyRegistrationProvider.notifier)
        ..reset()
        ..updatePayMode(_payModeController.text);
    });
  }

  @override
  void dispose() {
    _agencyNameController.dispose();
    _whatsappController.dispose();
    _emailController.dispose();
    _payModeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(localUserProvider);
    final registrationState = ref.watch(agencyRegistrationProvider);

    // Show success / error feedback for registration
    ref.listen<AgencyRegistrationState>(agencyRegistrationProvider, (
      previous,
      next,
    ) async {
      if (next.isSubmitted &&
          (previous?.isSubmitted ?? false) != next.isSubmitted) {
        showSuccessMessage(
          context,
          'Agency registration submitted successfully!',
        );
        await refreshAgencyAndReturnToProfile(context, ref);
      } else if (next.error != null && next.error != previous?.error) {
        showErrorMessage(context, next.error!);
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppAppBar(
        title: 'Agency Registration',
        backgroundColor: Colors.white,
      ),
      // AppBar(
      //   backgroundColor: Colors.transparent,
      //   elevation: 0,
      //   leading: IconButton(
      //     icon: Icon(Icons.arrow_back, color: Colors.black87),
      //     onPressed: () => context.pop(),
      //   ),
      //   title: AppText(
      //     'Agency Registration',
      //     style: TextStyles.heading4(context).copyWith(
      //       color: Colors.black87,
      //       fontWeight: FontWeight.bold,
      //     ),
      //   ),
      //   centerTitle: true,
      // ),
      body: userAsync.when(
        data: (user) => _buildForm(context, user, registrationState),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: AppText(
            'Error loading user data',
            style: TextStyles.body(context),
          ),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    UserData? user,
    AgencyRegistrationState registrationState,
  ) {
    return SingleChildScrollView(
      padding: EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSpacing.md,
        bottom: AppSpacing.bottomPad(context),
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSpacing.sizedBoxMd,

            // User Info Section (View Only)
            _buildUserInfoSection(context, user),

            AppSpacing.sizedBoxMd,

            // Agency Registration Form
            _buildRegistrationForm(context, registrationState),

            AppSpacing.sizedBoxLg,

            AppSpacing.sizedBoxMd,

            // Submit Button
            AppButton(
              height: 45,
              text: registrationState.isSubmitted
                  ? 'Registration Submitted'
                  : 'Register Agency',
              isEnabled:
                  !registrationState.isLoading &&
                  !registrationState.isSubmitted &&
                  registrationState.registration?.isValid == true &&
                  user != null,
              isLoading: registrationState.isLoading,

              onPressed:
                  registrationState.isLoading || registrationState.isSubmitted
                  ? null
                  : () {
                      if (user == null) return;
                      if (!_formKey.currentState!.validate()) {
                        return;
                      }
                      ref
                          .read(agencyRegistrationProvider.notifier)
                          .submitRegistration(user.id);
                    },
            ),

            AppSpacing.sizedBoxMd,
          ],
        ),
      ),
    );
  }

  Widget _buildUserInfoSection(BuildContext context, UserData? user) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Profile Photo at top center
        (user?.avatarUrl != null && user!.avatarUrl!.isNotEmpty)
            ? CachedCircleAvatar(
                imageUrl: user.avatarUrl!,
                radius: ScreenSize.width / 8,
              )
            : CircleAvatar(
                radius: ScreenSize.width / 8,
                backgroundColor: Colors.grey.shade300,
                child: Icon(
                  Icons.person,
                  size: AspectSize.scale(context, 40),
                  color: Colors.grey.shade600,
                ),
              ),
        AppSpacing.sizedBoxMd,

        // User Details - Simple TextFields
        Column(
          children: [
            // Name TextField - prefilled and non-editable
            _buildTextField(
              context,
              controller: TextEditingController(
                text: user?.name ?? user?.username ?? 'Guest',
              ),
              label: 'Name',
              hint: 'Enter your name',
              isEnabled: false,
              onChanged: (value) => {},
            ),
            AppSpacing.sizedBoxMd,
            _buildTextField(
              context,
              controller: TextEditingController(
                text: user?.id.toString() ?? '--',
              ),
              label: 'User ID',
              hint: 'Enter your User ID',
              isEnabled: false,
              onChanged: (value) => {},
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegistrationForm(
    BuildContext context,
    AgencyRegistrationState registrationState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Agency Name
        _buildTextField(
          context,
          controller: _agencyNameController,
          label: 'Agency Name',
          hint: 'Enter your agency name',
          onChanged: (value) {
            ref
                .read(agencyRegistrationProvider.notifier)
                .updateAgencyName(value);
          },
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter agency name';
            }
            return null;
          },
        ),

        AppSpacing.sizedBoxMd,

        // WhatsApp Contact
        _buildTextField(
          context,
          controller: _whatsappController,
          label: 'Agency Contact (WhatsApp)',
          hint: 'Enter WhatsApp number',
          keyboardType: TextInputType.phone,
          onChanged: (value) => ref
              .read(agencyRegistrationProvider.notifier)
              .updateWhatsappContact(value),
          validator: AppValidations.validateAgencyContactPhone,
        ),

        AppSpacing.sizedBoxMd,

        // Agency Email
        _buildTextField(
          context,
          controller: _emailController,
          label: 'Agency Email',
          hint: 'Enter agency email',
          keyboardType: TextInputType.emailAddress,
          onChanged: (value) => ref
              .read(agencyRegistrationProvider.notifier)
              .updateAgencyEmail(value),
          validator: AppValidations.validateEmail,
        ),

        AppSpacing.sizedBoxMd,

        // Pay Mode
        _buildTextField(
          isEnabled: false,
          context,
          controller: _payModeController,
          label: 'Pay Mode',
          hint: 'Enter payment method',
          onChanged: (value) => ref
              .read(agencyRegistrationProvider.notifier)
              .updatePayMode(value),
        ),
      ],
    );
  }

  Widget _buildTextField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String hint,
    TextInputType? keyboardType,
    required Function(String) onChanged,
    bool isEnabled = true,
    String? Function(String?)? validator,
  }) {
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: Colors.grey.shade300),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          label,
          style: TextStyles.body1(
            context,
          ).copyWith(fontWeight: FontWeight.w500),
        ),
        AppSpacing.sizedBoxSm,
        TextFormField(
          enabled: isEnabled,
          controller: controller,
          keyboardType: keyboardType,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          validator: validator,
          style: TextStyles.body(context).copyWith(color: Colors.black87),
          decoration: InputDecoration(
            constraints: BoxConstraints(maxHeight: validator == null ? 40 : 56),
            border: fieldBorder,
            enabledBorder: fieldBorder,
            filled: true,
            fillColor: Colors.grey.shade200,
            focusedBorder: fieldBorder.copyWith(
              borderSide: BorderSide(color: Theme.of(context).primaryColor),
            ),
            errorBorder: fieldBorder.copyWith(
              borderSide: const BorderSide(color: Colors.red),
            ),
            focusedErrorBorder: fieldBorder.copyWith(
              borderSide: const BorderSide(color: Colors.red),
            ),
            hintText: hint,
            hintStyle: TextStyles.body(
              context,
            ).copyWith(color: Colors.grey.shade500),
            contentPadding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            errorStyle: TextStyles.caption(context).copyWith(
              color: Colors.red.shade700,
              fontSize: 11,
            ),
          ),
          onChanged: onChanged,
        ),
      ],
    );
  }
}
