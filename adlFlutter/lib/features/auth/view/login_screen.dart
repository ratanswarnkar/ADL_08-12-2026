import 'package:grandMastii/core/localization/localization.dart';
import 'package:grandMastii/core/theme/back_ground_theme.dart';
import 'package:grandMastii/core/utils/app_messaging.dart';
import 'package:grandMastii/core/utils/app_sizing.dart';
import 'package:grandMastii/core/utils/app_spacing.dart';
import 'package:grandMastii/core/utils/app_text_styles.dart';
import 'package:grandMastii/core/utils/app_validations.dart';
import 'package:grandMastii/core/routes/route_name.dart';
import 'package:grandMastii/core/utils/color_const.dart';
import 'package:grandMastii/features/auth/providers/session_cache.dart';
import 'package:grandMastii/features/auth/repository/auth_repository.dart';
import 'package:grandMastii/shared/widgets/app_bar_back_button.dart';
import 'package:grandMastii/shared/widgets/app_button.dart';
import 'package:grandMastii/shared/widgets/app_text.dart';
import 'package:grandMastii/shared/widgets/loading_interaction_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/widgets/google_signing_button.dart';
import '../models/country.dart';
import '../providers/auth_provider.dart';
import '../providers/country_provider.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const Country _defaultIndiaCountry = Country(
    name: 'India',
    dialCode: '+91',
    iso: 'IN',
    phoneLength: 10,
  );

  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final AuthRepository _authRepository = AuthRepository();

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _hasUserSelectedCountry = false;

  Country? _selectedCountry = _defaultIndiaCountry;

  @override
  void initState() {
    super.initState();
    _phoneController.addListener(() => setState(() {}));
    _passwordController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleSelectCountry(Country country) {
    setState(() {
      _selectedCountry = country;
      _hasUserSelectedCountry = true;
    });
  }

  // ================= LOGIN =================
  Future<void> _handleLogin() async {
    final mobile = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    if (mobile.isEmpty || password.isEmpty) return;

    final cleanMobile = mobile.replaceAll(RegExp(r'[^0-9]'), '');

    setState(() => _isLoading = true);

    try {
      final response = await _authRepository.loginWithPassword(
        mobile: cleanMobile,
        password: password,
      );

      /// ✅ SUCCESS LOGIN
      if (response.isSuccess && response.data != null) {
        final user = response.requiredData.data!;

        ref
            .read(authControllerProvider.notifier)
            .updateAuthState(
              uid: user.id.toString(),
              email: user.email,
              displayName: user.name,
              photoUrl: user.avatarUrl,
              phoneNumber: user.phone,
            );

        invalidateUserSessionCaches(ref);

        context.go(RoutePath.home);
        return;
      }

      /// ❗ HANDLE ERROR
      final error = response.error;

      /// 🔥 USER NOT FOUND → REGISTER SCREEN
      if (error?.details?["shouldRegister"] == true) {
        context.push(
          RoutePath.register,
          extra: {
            "phoneNumber": cleanMobile, // ✅ FIX
            "countryId": _selectedCountry?.id,
          },
          // extra: {"phone": cleanMobile, "countryId": _selectedCountry?.id},
        );
        return;
      }

      /// ❌ NORMAL ERROR
      showErrorMessage(context, error?.message ?? "Login failed");
    } catch (e) {
      showErrorMessage(context, e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ScreenSize.init(context);
    final countries = ref.watch(countryProvider);
    debugPrint(
      '[LoginScreen] build: selected=${_selectedCountry?.name} ${_selectedCountry?.dialCode}, '
      'userSelected=$_hasUserSelectedCountry, countriesCount=${countries.length}',
    );

    /// Auto select country (prefer India as default until user chooses manually)
    if (!_hasUserSelectedCountry && countries.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          final indiaCountry = countries.cast<Country?>().firstWhere(
            (country) =>
                country != null &&
                (country.iso?.toUpperCase() == 'IN' ||
                    country.name.toLowerCase() == 'india' ||
                    country.dialCode.replaceAll(RegExp(r'[^0-9]'), '') ==
                        '91'),
            orElse: () => null,
          );
          debugPrint(
            '[LoginScreen] auto-select check: india=${indiaCountry?.name} ${indiaCountry?.dialCode}, '
            'current=${_selectedCountry?.name} ${_selectedCountry?.dialCode}',
          );
          if (indiaCountry != null &&
              (_selectedCountry?.dialCode != indiaCountry.dialCode ||
                  _selectedCountry?.name != indiaCountry.name)) {
            debugPrint(
              '[LoginScreen] auto-select update -> ${indiaCountry.name} ${indiaCountry.dialCode}',
            );
            setState(() => _selectedCountry = indiaCountry);
          }
        }
      });
    }

    final phone = _phoneController.text.trim();

    final phoneError = phone.isNotEmpty && _selectedCountry != null
        ? AppValidations.validatePhoneNumber(
            phone,
            _selectedCountry!.phoneLength,
          )
        : null;

    final canLogin =
        phoneError == null &&
        phone.isNotEmpty &&
        _passwordController.text.isNotEmpty;

    return LoadingInteractionOverlay(
      isBlocking: _isLoading,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: const AppBarBackButton(),
        ),
        body: AppImageBackground(
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: AppSpacing.lg,
                vertical: AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// TITLE
                  AppGradientText(
                    "Welcome Back",
                    gradientType: AppGradientType.gold,
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                  ),

                  AppSpacing.sizedBoxSm,

                  AppText(
                    "Login with your mobile & password",
                    style: TextStyles.body(
                      context,
                    ).copyWith(color: AppColor.white),
                  ),

                  SizedBox(height: AppSpacing.xl * 1.5),

                  /// PHONE FIELD
                  _PhoneField(
                    selectedCountry: _selectedCountry,
                    phoneController: _phoneController,
                    onSelectCountry: _handleSelectCountry,
                    isCountrySelected: _selectedCountry != null,
                  ),

                  if (phoneError != null) ...[
                    AppSpacing.sizedBoxSm,
                    AppText(
                      phoneError,
                      style: TextStyles.caption(
                        context,
                      ).copyWith(color: AppColor.white),
                    ),
                  ],

                  SizedBox(height: AppSpacing.lg),

                  /// PASSWORD FIELD (FINAL UI)
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColor.gold, width: 1.5),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.lock_outline, color: AppColor.gold),

                        const SizedBox(width: 10),

                        Expanded(
                          child: TextField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: TextStyles.body(
                              context,
                            ).copyWith(color: AppColor.gold),
                            decoration: const InputDecoration(
                              hintText: "Enter Password",
                              border: InputBorder.none,
                            ),
                          ),
                        ),

                        IconButton(
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: AppColor.gold,
                          ),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  SizedBox(height: AppSpacing.sm),

                  /// FORGOT PASSWORD
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text("Forgot Password?"),
                    ),
                  ),

                  const Spacer(),

                  /// LOGIN BUTTON
                  AppButton(
                    text: "Login",
                    isEnabled: canLogin && !_isLoading,
                    isLoading: _isLoading,
                    onPressed: canLogin ? _handleLogin : null,
                  ),

                  AppSpacing.sizedBoxMd,

                  /// GOOGLE LOGIN
                  Center(child: GoogleSigningButton(true)),

                  AppSpacing.sizedBoxSm,

                  /// REGISTER
                  // Center(
                  //   child: TextButton(
                  //     onPressed: () {
                  //       context.push(RoutePath.register);
                  //     },
                  //     child: const Text("Don't have an account? Sign Up"),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// class LoginScreen extends ConsumerStatefulWidget {
//   const LoginScreen({super.key});
//
//   @override
//   ConsumerState<LoginScreen> createState() => _LoginScreenState();
// }
//
// // class _LoginScreenState extends ConsumerState<LoginScreen> {
// //   final TextEditingController _phoneController = TextEditingController();
// //   final AuthRepository _authRepository = AuthRepository();
// //   bool _isLoading = false;
// //   Country? _selectedCountry;
// //
// //   @override
// //   void initState() {
// //     super.initState();
// //     _phoneController.addListener(() => setState(() {}));
// //   }
// //
// //   @override
// //   void dispose() {
// //     _phoneController.dispose();
// //     super.dispose();
// //   }
// //
// //   void _handleSelectCountry(Country country) {
// //     setState(() => _selectedCountry = country);
// //   }
// //
// //   Future<void> _handleSendOtp() async {
// //     final phoneInput = _phoneController.text.trim();
// //     if (phoneInput.isEmpty) return;
// //
// //     // API expects just the mobile number (10 digits), not country code
// //     final cleanMobile = phoneInput.replaceAll(RegExp(r'[^0-9]'), '');
// //
// //     setState(() {
// //       _isLoading = true;
// //     });
// //
// //     try {
// //       final response = await _authRepository.sendOtp(cleanMobile);
// //
// //       if (response.isSuccess) {
// //         showSuccessMessage(
// //           context,
// //           TranslationKeys.authOtpSentSuccessfully.tr(ref),
// //         );
// //
// //         // Navigate to OTP verification screen with formatted phone and country info
// //         final formatted = '${_selectedCountry!.dialCode} $phoneInput';
// //         final otpData = {
// //           'phoneNumber': formatted,
// //           'countryId': _selectedCountry!.id,
// //         };
// //         if (mounted) {
// //           context.push(RoutePath.otp, extra: otpData);
// //         }
// //       } else {
// //         showErrorMessage(
// //           context,
// //           response.error?.message ??
// //               TranslationKeys.authFailedToSendOtp.tr(ref),
// //         );
// //       }
// //     } catch (e) {
// //       showErrorMessage(
// //         context,
// //         TranslationKeys.authErrorOccurred
// //             .tr(ref)
// //             .replaceAll('{0}', e.toString()),
// //       );
// //     } finally {
// //       if (mounted) {
// //         setState(() {
// //           _isLoading = false;
// //         });
// //       }
// //     }
// //   }
// //
// //   @override
// //   Widget build(BuildContext context) {
// //     ScreenSize.init(context);
// //     final theme = Theme.of(context);
// //     // Watch countries to update selected country if list changes
// //     final countries = ref.watch(countryProvider);
// //
// //     // Ensure we have a selected country (use first from list if not set)
// //     if (_selectedCountry == null && countries.isNotEmpty) {
// //       // Use post frame callback to avoid setState during build
// //       WidgetsBinding.instance.addPostFrameCallback((_) {
// //         if (mounted && _selectedCountry == null) {
// //           setState(() {
// //             _selectedCountry = countries.first;
// //           });
// //         }
// //       });
// //     }
// //     final phoneInput = _phoneController.text.trim();
// //     final hasInput = phoneInput.isNotEmpty;
// //     final phoneError = hasInput && _selectedCountry != null
// //         ? AppValidations.validatePhoneNumber(
// //             phoneInput,
// //             _selectedCountry!.phoneLength,
// //           )
// //         : null;
// //     final canProceed =
// //         phoneError == null && hasInput && _selectedCountry != null;
// //     return LoadingInteractionOverlay(
// //       isBlocking: _isLoading,
// //       child: Scaffold(
// //         resizeToAvoidBottomInset: false,
// //         extendBodyBehindAppBar: true,
// //         backgroundColor: Colors.transparent,
// //         appBar: AppBar(
// //           backgroundColor: Colors.transparent,
// //           elevation: 0,
// //           leading: const AppBarBackButton(),
// //         ),
// //         body: SizedBox(
// //           height: ScreenSize.height,
// //           width: ScreenSize.width,
// //           child: AppImageBackground(
// //             child: SafeArea(
// //               child: Column(
// //                 children: [
// //                   Expanded(
// //                     child: Padding(
// //                       padding: EdgeInsets.symmetric(
// //                         horizontal: AppSpacing.lg,
// //                         vertical: AppSpacing.lg,
// //                       ),
// //                       child: Column(
// //                         crossAxisAlignment: CrossAxisAlignment.start,
// //                         children: [
// //                           AppGradientText(
// //                             TranslationKeys.authWelcomeToApp
// //                                 .tr(ref)
// //                                 .replaceAll('{0}', Label.appName),
// //                             gradientType: AppGradientType.gold,
// //                             fontSize: 26,
// //                             fontWeight: FontWeight.w700,
// //                             // style: TextStyles.heading1(context).copyWith(
// //                             //   fontWeight: FontWeight.w700,
// //                             //   color: theme.cardColor,
// //                             // ),
// //                           ),
// //                           AppSpacing.sizedBoxSm,
// //                           AppText(
// //                             TranslationKeys.authMeetFriends.tr(ref),
// //                             style: TextStyles.body(
// //                               context,
// //                             ).copyWith(color: AppColor.white),
// //                           ),
// //                           SizedBox(height: AppSpacing.xl * 1.5),
// //                           _PhoneField(
// //                             selectedCountry: _selectedCountry,
// //                             phoneController: _phoneController,
// //                             onSelectCountry: _handleSelectCountry,
// //                             isCountrySelected: _selectedCountry != null,
// //                           ),
// //                           if (phoneError != null) ...[
// //                             AppSpacing.sizedBoxSm,
// //                             AppText(
// //                               phoneError,
// //                               style: TextStyles.caption(
// //                                 context,
// //                               ).copyWith(color: AppColor.white),
// //                             ),
// //                           ],
// //                           SizedBox(height: ScreenSize.height / 15),
// //                           AppButton(
// //                             color: Colors.black,
// //                             shadowAllowed: false,
// //                             text: _isLoading
// //                                 ? TranslationKeys.authSending.tr(ref)
// //                                 : TranslationKeys.authNext.tr(ref),
// //                             disableColor: theme.focusColor.withValues(
// //                               alpha: .3,
// //                             ),
// //                             isEnabled: canProceed && !_isLoading,
// //                             onPressed: canProceed && !_isLoading
// //                                 ? _handleSendOtp
// //                                 : null,
// //                           ),
// //                         ],
// //                       ),
// //                     ),
// //                   ),
// //
// //                   Container(
// //                     width: ScreenSize.width,
// //                     padding: EdgeInsets.only(
// //                       left: AppSpacing.lg,
// //                       right: AppSpacing.lg,
// //                       bottom: AppSpacing.bottomPad(context),
// //                     ),
// //                     child: Column(
// //                       mainAxisSize: MainAxisSize.min,
// //                       crossAxisAlignment: CrossAxisAlignment.center,
// //                       children: [
// //                         AppText(
// //                           TranslationKeys.authOtherLoginWays.tr(ref),
// //                           style: TextStyles.body1(context).copyWith(
// //                             color: theme.hintColor,
// //                             fontWeight: FontWeight.w600,
// //                           ),
// //                         ),
// //                         AppSpacing.sizedBoxMd,
// //                         GoogleSigningButton(true),
// //                         AppSpacing.sizedBoxMd,
// //                         AppText(
// //                           TranslationKeys.authAccountInfoOnlyLogin.tr(ref),
// //                           style: TextStyles.caption(
// //                             context,
// //                           ).copyWith(color: theme.hintColor),
// //                         ),
// //                       ],
// //                     ),
// //                   ),
// //                 ],
// //               ),
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }
// class _LoginScreenState extends ConsumerState<LoginScreen> {
//   final TextEditingController _phoneController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//
//   final AuthRepository _authRepository = AuthRepository();
//
//   bool _isLoading = false;
//   bool _obscurePassword = true;
//
//   Country? _selectedCountry;
//
//   @override
//   void initState() {
//     super.initState();
//     _phoneController.addListener(() => setState(() {}));
//     _passwordController.addListener(() => setState(() {}));
//   }
//
//   @override
//   void dispose() {
//     _phoneController.dispose();
//     _passwordController.dispose();
//     super.dispose();
//   }
//
//   void _handleSelectCountry(Country country) {
//     setState(() => _selectedCountry = country);
//   }
//
//   // ================= LOGIN =================
//   Future<void> _handleLogin() async {
//     final mobile = _phoneController.text.trim();
//     final password = _passwordController.text.trim();
//
//     if (mobile.isEmpty || password.isEmpty) return;
//
//     final cleanMobile = mobile.replaceAll(RegExp(r'[^0-9]'), '');
//
//     setState(() => _isLoading = true);
//
//     try {
//       final response = await _authRepository.loginWithPassword(
//         mobile: cleanMobile,
//         password: password,
//       );
//
//       if (response.isSuccess && response.data != null) {
//         final user = response.requiredData.data!;
//
//         ref
//             .read(authControllerProvider.notifier)
//             .updateAuthState(
//               uid: user.id.toString(),
//               email: user.email,
//               displayName: user.name,
//               photoUrl: user.avatarUrl,
//               phoneNumber: user.phone,
//             );
//
//         context.go(RoutePath.home);
//       } else {
//         showErrorMessage(context, response.error?.message ?? "Login failed");
//       }
//     } catch (e) {
//       showErrorMessage(context, e.toString());
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     ScreenSize.init(context);
//     final theme = Theme.of(context);
//     final countries = ref.watch(countryProvider);
//
//     /// Auto select country
//     if (_selectedCountry == null && countries.isNotEmpty) {
//       WidgetsBinding.instance.addPostFrameCallback((_) {
//         if (mounted) {
//           setState(() => _selectedCountry = countries.first);
//         }
//       });
//     }
//
//     final phone = _phoneController.text.trim();
//
//     final phoneError = phone.isNotEmpty && _selectedCountry != null
//         ? AppValidations.validatePhoneNumber(
//             phone,
//             _selectedCountry!.phoneLength,
//           )
//         : null;
//
//     final canLogin =
//         phoneError == null &&
//         phone.isNotEmpty &&
//         _passwordController.text.isNotEmpty;
//
//     return LoadingInteractionOverlay(
//       isBlocking: _isLoading,
//       child: Scaffold(
//         backgroundColor: Colors.transparent,
//         extendBodyBehindAppBar: true,
//         appBar: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           leading: const AppBarBackButton(),
//         ),
//         body: AppImageBackground(
//           child: SafeArea(
//             child: Padding(
//               padding: EdgeInsets.symmetric(
//                 horizontal: AppSpacing.lg,
//                 vertical: AppSpacing.lg,
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   /// TITLE
//                   AppGradientText(
//                     "Welcome Back",
//                     gradientType: AppGradientType.gold,
//                     fontSize: 26,
//                     fontWeight: FontWeight.w700,
//                   ),
//
//                   AppSpacing.sizedBoxSm,
//
//                   AppText(
//                     "Login with your mobile & password",
//                     style: TextStyles.body(
//                       context,
//                     ).copyWith(color: AppColor.white),
//                   ),
//
//                   SizedBox(height: AppSpacing.xl * 1.5),
//
//                   /// PHONE FIELD
//                   _PhoneField(
//                     selectedCountry: _selectedCountry,
//                     phoneController: _phoneController,
//                     onSelectCountry: _handleSelectCountry,
//                     isCountrySelected: _selectedCountry != null,
//                   ),
//
//                   if (phoneError != null) ...[
//                     AppSpacing.sizedBoxSm,
//                     AppText(
//                       phoneError,
//                       style: TextStyles.caption(
//                         context,
//                       ).copyWith(color: AppColor.white),
//                     ),
//                   ],
//
//                   SizedBox(height: 20),
//
//                   /// PASSWORD FIELD
//                   Container(
//                     decoration: BoxDecoration(
//                       border: Border(
//                         bottom: BorderSide(color: AppColor.gold, width: 1.2),
//                       ),
//                     ),
//                     child: TextField(
//                       controller: _passwordController,
//                       obscureText: _obscurePassword,
//                       style: TextStyles.body(
//                         context,
//                       ).copyWith(color: AppColor.gold),
//                       decoration: InputDecoration(
//                         hintText: "Enter Password",
//                         border: InputBorder.none,
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             _obscurePassword
//                                 ? Icons.visibility_off
//                                 : Icons.visibility,
//                             color: AppColor.gold,
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _obscurePassword = !_obscurePassword;
//                             });
//                           },
//                         ),
//                       ),
//                     ),
//                   ),
//
//                   SizedBox(height: 10),
//
//                   /// FORGOT PASSWORD
//                   Align(
//                     alignment: Alignment.centerRight,
//                     child: TextButton(
//                       onPressed: () {
//                         // TODO: Forgot password
//                       },
//                       child: const Text("Forgot Password?"),
//                     ),
//                   ),
//
//                   const Spacer(),
//
//                   /// LOGIN BUTTON
//                   AppButton(
//                     text: "Login",
//                     isEnabled: canLogin && !_isLoading,
//                     onPressed: canLogin ? _handleLogin : null,
//                   ),
//
//                   AppSpacing.sizedBoxMd,
//
//                   /// GOOGLE LOGIN
//                   Center(child: GoogleSigningButton(true)),
//
//                   AppSpacing.sizedBoxSm,
//
//                   /// REGISTER
//                   Center(
//                     child: TextButton(
//                       onPressed: () {
//                         context.push(RoutePath.register);
//                       },
//                       child: const Text("Don't have an account? Sign Up"),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

class _PhoneField extends ConsumerWidget {
  const _PhoneField({
    required this.selectedCountry,
    required this.phoneController,
    required this.onSelectCountry,
    required this.isCountrySelected,
  });

  final Country? selectedCountry;
  final TextEditingController phoneController;
  final ValueChanged<Country> onSelectCountry;
  final bool isCountrySelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // final theme = Theme.of(context);
    return Container(
      padding: EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Colors.transparent,
        border: Border(bottom: BorderSide(color: AppColor.gold, width: 1.2)),
      ),
      child: Row(
        children: [
          _CountrySelector(
            selectedCountry: selectedCountry,
            onTap: () async {
              final result = await context.push<Country>(
                RoutePath.selectCountry,
              );
              if (result != null) {
                onSelectCountry(result);
              }
            },
          ),
          AppSpacing.sizedBoxMd,
          Expanded(
            child: TextField(
              cursorColor: AppColor.primary,
              controller: phoneController,
              keyboardType: TextInputType.number,
              enabled: isCountrySelected, // Disable until country is selected
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.transparent,
                hintText: isCountrySelected
                    ? TranslationKeys.authPhoneNumber.tr(ref)
                    : 'Select country first',
                hintStyle: TextStyles.body(context).copyWith(
                  color: isCountrySelected
                      ? AppColor.bottomNavDarkBg
                      : AppColor.bottomNavDarkBg,
                ),
                focusedBorder: InputBorder.none,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                counterText: '',
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (v) {
                if (v.isNotEmpty) {}
              },
              maxLength: selectedCountry?.phoneLength ?? 10,
              onTapOutside: (v) {
                FocusScope.of(context).unfocus();
              },
              style: TextStyles.body(context).copyWith(
                fontWeight: FontWeight.w500,
                color: isCountrySelected ? AppColor.gold : AppColor.gold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountrySelector extends StatelessWidget {
  const _CountrySelector({required this.selectedCountry, required this.onTap});

  final Country? selectedCountry;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          top: AppSpacing.sm,
          bottom: AppSpacing.sm,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppText(
              selectedCountry?.dialCode ?? '+91',
              style: TextStyles.body(context).copyWith(
                fontWeight: FontWeight.w600,
                color: selectedCountry == null ? AppColor.gold : AppColor.gold,
              ),
            ),
            AppSpacing.sizedBoxSm,
            Icon(
              Icons.arrow_drop_down_rounded,
              color: AppColor.gold,
              size: AspectSize.scale(context, 30),
            ),
          ],
        ),
      ),
    );
  }
}
