import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart' show StateNotifierProvider;
import 'package:go_router/go_router.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:state_notifier/state_notifier.dart';
import '../../../core/api/services/subscription_manager.dart';
import '../../../core/routes/route_name.dart';
import '../models/auth_user.dart';
import '../models/google_signin_response.dart';
import '../repository/auth_repository.dart';
import '../state/auth_state.dart';
import 'register_provider.dart';
import '../../../core/utils/app_messaging.dart';
import '../../../core/utils/app_text_styles.dart';
import '../../../shared/widgets/app_text.dart';
import '../../../shared/widgets/app_button.dart';

class AuthController extends StateNotifier<AuthState> {
  AuthController(this.ref) : super(const AuthState()) {
    _initializeAuth();
  }

  final Ref ref;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final AuthRepository _authRepository = AuthRepository();
  StreamSubscription<GoogleSignInAuthenticationEvent>? _authEventSubscription;
  BuildContext? _context;
  bool _isAutomaticSignIn = false; // Track if sign-in is from automatic attempt
  bool _sessionRestored =
      false; // Track if session was restored from local data

  void _initializeAuth() {
    // Initialize GoogleSignIn
    GoogleSignIn.instance
        .initialize()
        .then((_) {
          // Listen to authentication events
          _authEventSubscription = GoogleSignIn.instance.authenticationEvents
              .listen(
                _handleAuthenticationEvent,
                onError: _handleAuthenticationError,
              );

          // Attempt lightweight authentication (silent sign-in if possible)
          // This will trigger a sign-in event if user has previously signed in
          // We'll show a dialog to confirm before proceeding
          _isAutomaticSignIn = true;
          // GoogleSignIn.instance.attemptLightweightAuthentication();
        })
        .catchError((error) {
          // Initialization error - continue without auto-sign-in
        });

    // Listen to Firebase auth state changes
    _auth.authStateChanges().listen((User? firebaseUser) {
      if (firebaseUser != null) {
        state = AuthState(
          status: AuthStatus.authenticated,
          user: AuthUser.fromFirebaseUser(firebaseUser),
        );
        _sessionRestored = false; // Reset flag when Firebase user is present
      } else {
        // Don't override restored session state (for phone-based auth)
        if (_sessionRestored && state.status == AuthStatus.authenticated) {
          return;
        }
        // Only update to unauthenticated if not currently loading and session not restored
        if (state.status != AuthStatus.loading && !_sessionRestored) {
          state = const AuthState(status: AuthStatus.unauthenticated);
        } else {}
      }
    });
  }

  Future<void> _handleAuthenticationEvent(
    GoogleSignInAuthenticationEvent event,
  ) async {
    final GoogleSignInAccount? user = switch (event) {
      GoogleSignInAuthenticationEventSignIn() => event.user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };

    if (user != null) {
      // If this is an automatic sign-in attempt, show confirmation dialog
      if (_isAutomaticSignIn && _context != null) {
        _isAutomaticSignIn = false; // Reset flag

        final userEmail = user.email;
        final shouldProceed = await _showAutoSignInConfirmationDialog(
          userEmail.isNotEmpty ? userEmail : 'User',
        );

        if (!shouldProceed) {
          await GoogleSignIn.instance.signOut();
          return;
        }
      } else {
        _isAutomaticSignIn = false; // Reset flag for manual sign-in
      }

      // User signed in via Google - now authenticate with Firebase
      _signInToFirebase(user);
    } else {
      _isAutomaticSignIn = false; // Reset flag
      // User signed out
      state = const AuthState(status: AuthStatus.unauthenticated);
    }
  }

  /// Show confirmation dialog for automatic sign-in
  Future<bool> _showAutoSignInConfirmationDialog(String email) async {
    if (_context == null) {
      return false;
    }

    final result = await showDialog<bool>(
      context: _context!,
      barrierDismissible: false,
      builder: (context) => _AutoSignInConfirmationDialog(email: email),
    );

    return result ?? false;
  }

  void _handleAuthenticationError(Object error) {
    if (error is GoogleSignInException) {}

    final errorMessage = error is GoogleSignInException
        ? error.description ?? 'Google Sign-In error'
        : error.toString();

    state = state.copyWith(
      status: AuthStatus.error,
      errorMessage: errorMessage,
    );
  }

  Future<void> _signInToFirebase(GoogleSignInAccount googleUser) async {
    if (_context == null) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'Context is required for authentication',
      );
      return;
    }

    try {
      // Get Google user info
      final email = googleUser.email;
      final name = googleUser.displayName ?? 'User';
      final photoUrl = googleUser.photoUrl;

      if (email.isEmpty) {
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: 'Email is required for authentication',
        );
        if (_context != null) {
          showErrorMessage(_context!, 'Email is required for authentication');
        }
        return;
      }

      // Send the Google ID token; the backend verifies it with Google and
      // takes the email from the verified token (never from the client).
      final idToken = googleUser.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        const msg = 'Google sign-in is not set up for this app build yet.';
        state = state.copyWith(status: AuthStatus.error, errorMessage: msg);
        if (_context != null) showErrorMessage(_context!, msg);
        return;
      }
      final response = await _authRepository.verifiedGoogleSignIn(
        idToken: idToken,
      );

      if (response.isSuccess && response.data != null) {
        final checkResponse = response.requiredData;

        // Check if user exists
        if (checkResponse.userExists && checkResponse.accessToken != null) {
          // User exists - authenticate them
          await _handleExistingUser(checkResponse, email, name, photoUrl);
        } else {
          // User doesn't exist - navigate to register screen with Google data
          await _handleNewUser(email, name, photoUrl);
        }
      } else {
        final errorMessage = response.error?.message ?? 'Authentication failed';
        unawaited(GoogleSignIn.instance.signOut().catchError((_) {}));
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: errorMessage,
        );
        if (_context != null) {
          showErrorMessage(_context!, errorMessage);
        }
      }
    } catch (e) {
      if (kDebugMode) print('[AuthController] Google backend sign-in error: $e');
      const errorMsg = 'Google sign-in failed. Please try again.';
      state = state.copyWith(status: AuthStatus.error, errorMessage: errorMsg);
      if (_context != null) {
        showErrorMessage(_context!, errorMsg);
      }
    }
  }

  Future<void> _handleExistingUser(
    GoogleSignInResponse checkResponse,
    String email,
    String name,
    String? photoUrl,
  ) async {
    final id = checkResponse.data?.id.toString() ?? '';
    await _authRepository.storeToken(
      checkResponse.accessToken!,
      checkResponse.tokenType,
      id,
    );

    // Fetch and save complete profile data from API
    if (checkResponse.data != null) {
      final userId = checkResponse.data!.id;
      await _authRepository.clearLocalUser();
      await _authRepository.fetchAndSaveProfile(userId, userId);
    }

    // Get the updated profile data from local DB
    final updatedUser = await _authRepository.getLocalUser();

    // Convert to RegisterResponse format for consistency
    final registerResponse = checkResponse.toRegisterResponse(updatedUser);

    // Update state with authenticated user
    if (registerResponse.data != null) {
      final userData = registerResponse.data!;

      state = AuthState(
        status: AuthStatus.authenticated,
        user: AuthUser(
          uid: userData.id.toString(),
          email: userData.email,
          displayName: userData.name,
          photoUrl: userData.avatarUrl,
          phoneNumber: userData.phone,
        ),
      );

      // Show success message
      if (_context != null) {
        showSuccessMessage(_context!, registerResponse.message);
      }

      // Sync subscriptions for cross-device consistency
      try {
        await SubscriptionManager.instance.syncSubscriptionsAfterLogin(
          userData.id,
        );
      } catch (e) {
        print('[AuthController] Failed to sync subscriptions on login: $e');
        // Don't fail login for subscription sync issues
      }
    } else {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: 'User data not available',
      );
    }
  }

  Future<void> _handleNewUser(
    String email,
    String name,
    String? photoUrl,
  ) async {
    // Hand over to registration; stop the Google button spinner.
    state = const AuthState(status: AuthStatus.unauthenticated);
    if (_context != null) {
      final googleData = {'email': email, 'name': name, 'photoUrl': photoUrl};
      // Use a post-frame callback to ensure navigation happens after build
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_context != null && _context!.mounted) {
          _context!.push(RoutePath.register, extra: googleData);
        }
      });
    }
  }

  /// Set context for showing messages
  /// Finish a server-verified login (Facebook / WhatsApp OTP). [json] is the
  /// backend response: register=true -> signed in; register=false -> open the
  /// existing registration screen with [registerExtra].
  Future<void> completeVerifiedLogin(
    Map<String, dynamic> json, {
    required Map<String, dynamic> registerExtra,
  }) async {
    final response = GoogleSignInResponse.fromJson(json);
    if (response.userExists && response.accessToken != null) {
      state = state.copyWith(status: AuthStatus.loading, errorMessage: null);
      final user = response.data;
      await _handleExistingUser(
        response,
        user?.email ?? '',
        user?.name ?? 'User',
        user?.avatarUrl,
      );
      return;
    }
    final ctx = _context;
    if (ctx != null && ctx.mounted) {
      ctx.push(RoutePath.register, extra: registerExtra);
    }
  }

  void setContext(BuildContext context) {
    _context = context;
  }

  /// Update auth state with user data (for phone/OTP sign-in)
  void updateAuthState({
    required String uid,
    String? email,
    String? displayName,
    String? photoUrl,
    String? phoneNumber,
  }) {
    state = AuthState(
      status: AuthStatus.authenticated,
      user: AuthUser(
        uid: uid,
        email: email,
        displayName: displayName,
        photoUrl: photoUrl,
        phoneNumber: phoneNumber,
      ),
    );
  }

  /// Restore session from local user data
  Future<void> restoreSession(dynamic userData) async {
    // Mark that session was restored to prevent Firebase listener from overriding
    _sessionRestored = true;

    state = AuthState(
      status: AuthStatus.authenticated,
      user: AuthUser(
        uid: userData.id.toString(),
        email: userData.email,
        displayName: userData.name,
        photoUrl: userData.avatarUrl,
        phoneNumber: userData.phone,
      ),
    );
  }

  /// Sign in with Google
  Future<void> signInWithGoogle() async {
    try {
      state = state.copyWith(status: AuthStatus.loading, errorMessage: null);

      // Mark as manual sign-in (not automatic)
      _isAutomaticSignIn = false;

      // Use the new authenticate() method
      final supportsAuth = GoogleSignIn.instance.supportsAuthenticate();

      if (supportsAuth) {
        await GoogleSignIn.instance.authenticate();
        // The authentication event will be handled by _handleAuthenticationEvent
      } else {
        // Fallback for platforms that don't support authenticate()
        throw Exception('Google Sign-In is not supported on this platform');
      }
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        // User cancelled - don't show as error
        state = state.copyWith(
          status: AuthStatus.unauthenticated,
          errorMessage: null,
        );
      } else {
        final isConfig =
            e.code == GoogleSignInExceptionCode.clientConfigurationError ||
            e.code == GoogleSignInExceptionCode.providerConfigurationError;
        final errorMsg = isConfig
            ? 'Google sign-in is not set up for this app build yet.'
            : 'Google sign-in failed. Please try again.';
        if (kDebugMode) print('[AuthController] Google sign-in error: ${e.code}');
        state = state.copyWith(
          status: AuthStatus.error,
          errorMessage: errorMsg,
        );
        if (_context != null && _context!.mounted) {
          showErrorMessage(_context!, errorMsg);
        }
      }
    } catch (e) {
      const errorMsg = 'Google sign-in failed. Please try again.';
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: errorMsg,
      );
      if (_context != null && _context!.mounted) {
        showErrorMessage(_context!, errorMsg);
      }
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      state = state.copyWith(status: AuthStatus.loading);

      await _authRepository.clearAuthData();

      await Future.wait([
        _auth.signOut().then(
          (_) => print('[AuthController] Firebase signOut() completed'),
        ),
        GoogleSignIn.instance.disconnect().then(
          (_) => print('[AuthController] GoogleSignIn.disconnect() completed'),
        ),
      ]);

      _sessionRestored = false; // Reset flag on sign out

      // Reset register provider to clear any stored Google authentication data
      // This prevents issues when switching between email and phone login methods
      try {
        ref.read(registerControllerProvider.notifier).reset();
      } catch (e) {
        print('[AuthController] Failed to reset register provider: $e');
      }

      state = const AuthState(status: AuthStatus.unauthenticated);

      if (_context != null) {
        showSuccessMessage(_context!, 'Signed out successfully');
      }
    } catch (e) {
      state = state.copyWith(
        status: AuthStatus.error,
        errorMessage: e.toString(),
      );
      if (_context != null) {
        showErrorMessage(_context!, 'Failed to sign out: ${e.toString()}');
      }
    }
  }

  @override
  void dispose() {
    _authEventSubscription?.cancel();
    super.dispose();
  }

  /// Get current user
  AuthUser? get currentUser => state.user;

  /// Check if user is authenticated
  bool get isAuthenticated => state.isAuthenticated;
}

final authControllerProvider = StateNotifierProvider<AuthController, AuthState>(
  (ref) => AuthController(ref),
);

/// Dialog to confirm automatic Google sign-in
class _AutoSignInConfirmationDialog extends StatelessWidget {
  const _AutoSignInConfirmationDialog({required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      backgroundColor: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Icon
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.account_circle,
                size: 40,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 16),

            // Title
            AppText(
              'Continue with Google?',
              style: TextStyles.heading4(context).copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),

            // Message
            AppText(
              'We found a previous sign-in for:\n$email',
              style: TextStyles.body1(context).copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: AppText(
                      'Cancel',
                      style: TextStyles.body1(context).copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppButton(
                    text: 'Continue',
                    isEnabled: true,
                    onPressed: () => Navigator.of(context).pop(true),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
