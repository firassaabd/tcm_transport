import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tcm_transport/core/utils/result.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/router/app_router.dart';
import '../data/auth_repository.dart';
import '../data/models/auth_response.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Password validation helper (shared by all register + reset pages)
// ─────────────────────────────────────────────────────────────────────────────

class PasswordStrength {
  const PasswordStrength({
    required this.hasMinLength,
    required this.hasUppercase,
    required this.hasLowercase,
    required this.hasDigit,
    required this.hasSpecial,
  });

  final bool hasMinLength;
  final bool hasUppercase;
  final bool hasLowercase;
  final bool hasDigit;
  final bool hasSpecial;

  bool get isValid =>
      hasMinLength && hasUppercase && hasLowercase && hasDigit && hasSpecial;

  static PasswordStrength check(String password) => PasswordStrength(
    hasMinLength: password.length >= 12,
    hasUppercase: password.contains(RegExp(r'[A-Z]')),
    hasLowercase: password.contains(RegExp(r'[a-z]')),
    hasDigit: password.contains(RegExp(r'[0-9]')),
    hasSpecial: password.contains(
      RegExp(r'[!@#\$%^&*(),.?":{}|<>_\-=+\[\]\\;~/`]'),
    ),
  );

  String? get errorMessage {
    if (isValid) return null;
    final msgs = <String>[];
    if (!hasMinLength) msgs.add('at least 12 characters');
    if (!hasUppercase) msgs.add('an uppercase letter');
    if (!hasLowercase) msgs.add('a lowercase letter');
    if (!hasDigit) msgs.add('a number');
    if (!hasSpecial) msgs.add('a special character');
    return 'Password must contain ${msgs.join(', ')}.';
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Login
// ─────────────────────────────────────────────────────────────────────────────

class LoginFormState {
  const LoginFormState({
    this.email = '',
    this.password = '',
    this.obscurePassword = true,
    this.isLoading = false,
    this.errorMessage,
  });

  final String email;
  final String password;
  final bool obscurePassword;
  final bool isLoading;
  final String? errorMessage;

  bool get isValid => email.trim().isNotEmpty && password.trim().isNotEmpty;

  LoginFormState copyWith({
    String? email,
    String? password,
    bool? obscurePassword,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) => LoginFormState(
    email: email ?? this.email,
    password: password ?? this.password,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    isLoading: isLoading ?? this.isLoading,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

class LoginController extends Notifier<LoginFormState> {
  @override
  LoginFormState build() => const LoginFormState();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  void setEmail(String v) => state = state.copyWith(email: v, clearError: true);
  void setPassword(String v) =>
      state = state.copyWith(password: v, clearError: true);
  void setIdentifier(String v) => setEmail(v); // legacy alias

  void togglePasswordVisibility() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);

  Future<String?> login() async {
    if (!state.isValid) return null;
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await _repo.login(
      email: state.email.trim().toLowerCase(),
      password: state.password,
    );

    return result.when(
      onSuccess: (data) {
        state = state.copyWith(isLoading: false);
        return AppConstants.mapApiRole(data.user.role);
      },
      onFailure: (error) {
        if (error.message == 'ACCOUNT_NOT_VERIFIED') {
          // Keep email in state so login page can pass it to verify page.
          state = state.copyWith(isLoading: false, clearError: true);
          return 'unverified';
        }
        state = state.copyWith(isLoading: false, errorMessage: error.message);
        return null;
      },
    );
  }
}

final loginControllerProvider =
    NotifierProvider<LoginController, LoginFormState>(LoginController.new);

// ─────────────────────────────────────────────────────────────────────────────
// Register
// ─────────────────────────────────────────────────────────────────────────────

class RegisterFormState {
  const RegisterFormState({
    this.email = '',
    this.password = '',
    this.confirmPassword = '',
    this.obscurePassword = true,
    this.obscureConfirm = true,
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  final String email;
  final String password;
  final String confirmPassword;
  final bool obscurePassword;
  final bool obscureConfirm;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  PasswordStrength get passwordStrength => PasswordStrength.check(password);

  bool get isValid =>
      email.trim().isNotEmpty &&
      passwordStrength.isValid &&
      password == confirmPassword;

  RegisterFormState copyWith({
    String? email,
    String? password,
    String? confirmPassword,
    bool? obscurePassword,
    bool? obscureConfirm,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    bool clearError = false,
  }) => RegisterFormState(
    email: email ?? this.email,
    password: password ?? this.password,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    obscurePassword: obscurePassword ?? this.obscurePassword,
    obscureConfirm: obscureConfirm ?? this.obscureConfirm,
    isLoading: isLoading ?? this.isLoading,
    isSuccess: isSuccess ?? this.isSuccess,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

class RegisterController extends Notifier<RegisterFormState> {
  @override
  RegisterFormState build() => const RegisterFormState();

  void setEmail(String v) => state = state.copyWith(email: v, clearError: true);
  void setPassword(String v) =>
      state = state.copyWith(password: v, clearError: true);
  void setConfirmPassword(String v) =>
      state = state.copyWith(confirmPassword: v, clearError: true);
  void togglePassword() =>
      state = state.copyWith(obscurePassword: !state.obscurePassword);
  void toggleConfirm() =>
      state = state.copyWith(obscureConfirm: !state.obscureConfirm);

  Future<bool> register(RegisterRequest req) async {
    if (state.email.trim().isEmpty || state.password.isEmpty) return false;
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref.read(authRepositoryProvider).register(req);

    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false, isSuccess: true);
        return true;
      },
      onFailure: (error) {
        state = state.copyWith(isLoading: false, errorMessage: error.message);
        return false;
      },
    );
  }
}

final registerControllerProvider =
    NotifierProvider<RegisterController, RegisterFormState>(
      RegisterController.new,
    );

// ─────────────────────────────────────────────────────────────────────────────
// Verify Email
// ─────────────────────────────────────────────────────────────────────────────

class VerifyEmailState {
  const VerifyEmailState({
    this.token = '',
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  final String token;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  bool get isValid => token.trim().isNotEmpty;

  VerifyEmailState copyWith({
    String? token,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    bool clearError = false,
  }) => VerifyEmailState(
    token: token ?? this.token,
    isLoading: isLoading ?? this.isLoading,
    isSuccess: isSuccess ?? this.isSuccess,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

class VerifyEmailController extends Notifier<VerifyEmailState> {
  @override
  VerifyEmailState build() => const VerifyEmailState();

  void setToken(String v) => state = state.copyWith(token: v, clearError: true);

  Future<bool> verify() async {
    if (!state.isValid) return false;
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref
        .read(authRepositoryProvider)
        .verifyEmail(state.token.trim());

    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false, isSuccess: true);
        return true;
      },
      onFailure: (error) {
        state = state.copyWith(isLoading: false, errorMessage: error.message);
        return false;
      },
    );
  }
}

final verifyEmailControllerProvider =
    NotifierProvider<VerifyEmailController, VerifyEmailState>(
      VerifyEmailController.new,
    );

// ─────────────────────────────────────────────────────────────────────────────
// Forgot Password
// ─────────────────────────────────────────────────────────────────────────────

class ForgotPasswordState {
  const ForgotPasswordState({
    this.email = '',
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  final String email;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  bool get isValid => email.trim().isNotEmpty;

  ForgotPasswordState copyWith({
    String? email,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    bool clearError = false,
  }) => ForgotPasswordState(
    email: email ?? this.email,
    isLoading: isLoading ?? this.isLoading,
    isSuccess: isSuccess ?? this.isSuccess,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

class ForgotPasswordController extends Notifier<ForgotPasswordState> {
  @override
  ForgotPasswordState build() => const ForgotPasswordState();

  void setEmail(String v) => state = state.copyWith(email: v, clearError: true);
  void setIdentifier(String v) => setEmail(v); // legacy alias

  Future<void> submit() async {
    if (!state.isValid) return;
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref
        .read(authRepositoryProvider)
        .forgotPassword(state.email.trim().toLowerCase());

    result.when(
      onSuccess: (_) =>
          state = state.copyWith(isLoading: false, isSuccess: true),
      onFailure: (e) =>
          state = state.copyWith(isLoading: false, errorMessage: e.message),
    );
  }
}

final forgotPasswordControllerProvider =
    NotifierProvider<ForgotPasswordController, ForgotPasswordState>(
      ForgotPasswordController.new,
    );

// ─────────────────────────────────────────────────────────────────────────────
// Reset Password
// ─────────────────────────────────────────────────────────────────────────────

class ResetPasswordState {
  const ResetPasswordState({
    this.token = '',
    this.password = '',
    this.confirmPassword = '',
    this.obscure = true,
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  final String token;
  final String password;
  final String confirmPassword;
  final bool obscure;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  PasswordStrength get strength => PasswordStrength.check(password);

  bool get isValid =>
      token.trim().isNotEmpty &&
      strength.isValid &&
      password == confirmPassword;

  ResetPasswordState copyWith({
    String? token,
    String? password,
    String? confirmPassword,
    bool? obscure,
    bool? isLoading,
    bool? isSuccess,
    String? errorMessage,
    bool clearError = false,
  }) => ResetPasswordState(
    token: token ?? this.token,
    password: password ?? this.password,
    confirmPassword: confirmPassword ?? this.confirmPassword,
    obscure: obscure ?? this.obscure,
    isLoading: isLoading ?? this.isLoading,
    isSuccess: isSuccess ?? this.isSuccess,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );
}

class ResetPasswordController extends Notifier<ResetPasswordState> {
  @override
  ResetPasswordState build() => const ResetPasswordState();

  void setToken(String v) => state = state.copyWith(token: v, clearError: true);
  void setPassword(String v) =>
      state = state.copyWith(password: v, clearError: true);
  void setConfirmPassword(String v) =>
      state = state.copyWith(confirmPassword: v, clearError: true);
  void toggleObscure() => state = state.copyWith(obscure: !state.obscure);

  Future<bool> submit() async {
    if (!state.isValid) return false;
    state = state.copyWith(isLoading: true, clearError: true);

    final result = await ref
        .read(authRepositoryProvider)
        .resetPassword(token: state.token.trim(), password: state.password);

    return result.when(
      onSuccess: (_) {
        state = state.copyWith(isLoading: false, isSuccess: true);
        return true;
      },
      onFailure: (error) {
        state = state.copyWith(isLoading: false, errorMessage: error.message);
        return false;
      },
    );
  }
}

final resetPasswordControllerProvider =
    NotifierProvider<ResetPasswordController, ResetPasswordState>(
      ResetPasswordController.new,
    );

// ─────────────────────────────────────────────────────────────────────────────
// Session helpers
// ─────────────────────────────────────────────────────────────────────────────

final currentUserRoleProvider = FutureProvider<String?>(
  (ref) => ref.watch(authRepositoryProvider).userRole,
);

final currentUserIdProvider = FutureProvider<String?>(
  (ref) => ref.watch(authRepositoryProvider).userId,
);

/// Maps internal role → home route
String homeRouteForRole(String role) => switch (role) {
  AppConstants.roleClient => AppRoutes.clientHome,
  AppConstants.roleDelivery => AppRoutes.deliveryDashboard,
  AppConstants.roleHub => AppRoutes.hubDetails,
  _ => AppRoutes.login,
};
