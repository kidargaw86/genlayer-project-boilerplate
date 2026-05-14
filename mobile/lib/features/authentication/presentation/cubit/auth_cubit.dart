import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/api_client.dart';
import 'package:mobile/core/session_store.dart';
import 'package:mobile/features/authentication/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/authentication/domain/entities/confirmation_method.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';
import 'package:mobile/features/authentication/domain/usecases/change_password_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/fetch_current_user_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/login_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/logout_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/register_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/resend_confirmation_use_case.dart';
import 'package:mobile/features/authentication/domain/usecases/verify_phone_use_case.dart';
import 'package:mobile/features/authentication/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required VerifyPhoneUseCase verifyPhoneUseCase,
    required ResendConfirmationUseCase resendConfirmationUseCase,
    required LogoutUseCase logoutUseCase,
    required FetchCurrentUserUseCase fetchCurrentUserUseCase,
    required ChangePasswordUseCase changePasswordUseCase,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _verifyPhoneUseCase = verifyPhoneUseCase,
        _resendConfirmationUseCase = resendConfirmationUseCase,
        _logoutUseCase = logoutUseCase,
        _fetchCurrentUserUseCase = fetchCurrentUserUseCase,
        _changePasswordUseCase = changePasswordUseCase,
        super(const AuthState.initial());

  factory AuthCubit.create() {
    final api = ApiClient();
    final session = SessionStore();
    final AuthRepository repository = AuthRepositoryImpl(api, session);
    return AuthCubit(
      loginUseCase: LoginUseCase(repository),
      registerUseCase: RegisterUseCase(repository),
      verifyPhoneUseCase: VerifyPhoneUseCase(repository),
      resendConfirmationUseCase: ResendConfirmationUseCase(repository),
      logoutUseCase: LogoutUseCase(repository),
      fetchCurrentUserUseCase: FetchCurrentUserUseCase(repository),
      changePasswordUseCase: ChangePasswordUseCase(repository),
    );
  }

  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final VerifyPhoneUseCase _verifyPhoneUseCase;
  final ResendConfirmationUseCase _resendConfirmationUseCase;
  final LogoutUseCase _logoutUseCase;
  final FetchCurrentUserUseCase _fetchCurrentUserUseCase;
  final ChangePasswordUseCase _changePasswordUseCase;

  Future<void> signIn(String email, String password) async {
    emit(const AuthState.loading());
    try {
      final (user, token) = await _loginUseCase(email, password);
      emit(AuthState.authenticated(user: user, token: token));
    } catch (e) {
      emit(AuthState.error(_toUserMessage(e)));
    }
  }

  /// Restores [AuthState.authenticated] from the stored token via `/api/auth/me`.
  Future<void> bootstrapSessionFromStore() async {
    final session = SessionStore();
    final token = await session.getAccessToken();
    if (token == null || token.isEmpty) {
      emit(const AuthState.initial());
      return;
    }

    try {
      final user = await _fetchCurrentUserUseCase();
      emit(AuthState.authenticated(user: user, token: token));
    } catch (_) {
      emit(const AuthState.initial());
    }
  }

  Future<String?> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    try {
      await _changePasswordUseCase(
        currentPassword: currentPassword,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      return null;
    } catch (e) {
      return _toUserMessage(e);
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String confirmEmail,
    required String phone,
    required String role,
    required String? clientType,
    required ConfirmationMethod confirmationMethod,
    required bool acceptedTerms,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(const AuthState.loading());
    try {
      final result = await _registerUseCase(
        name: name,
        email: email,
        confirmEmail: confirmEmail,
        phone: phone,
        role: role,
        clientType: clientType,
        confirmationMethod: confirmationMethod,
        acceptedTerms: acceptedTerms,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );

      if (!result.success && result.pendingMethod == null) {
        emit(AuthState.error(result.message ?? 'Registration failed.'));
        return;
      }

      emit(
        AuthState.registrationNextStep(
          confirmationMethod: result.pendingMethod ?? confirmationMethod,
          email: result.pendingEmail ?? email,
          phone: result.pendingPhone ?? phone,
          alreadyRegisteredPendingConfirmation: result.alreadyRegisteredPending,
        ),
      );
    } catch (e) {
      emit(AuthState.error(_toUserMessage(e)));
    }
  }

  Future<void> verifyPhone({required String phone, required String otp}) async {
    emit(const AuthState.loading());
    try {
      final verified = await _verifyPhoneUseCase(phone, otp);
      if (!verified) {
        emit(const AuthState.error('Invalid OTP.'));
        return;
      }
      emit(const AuthState.verificationSuccess());
    } catch (e) {
      final message = _toUserMessage(e);
      if (message.toLowerCase().contains('otp') ||
          message.toLowerCase().contains('verification code')) {
        emit(
          const AuthState.error(
            'The confirmation code is invalid or expired. '
            'Please check the code and try again, or resend a new code.',
          ),
        );
        return;
      }
      emit(AuthState.error(message));
    }
  }

  Future<void> resendConfirmation({
    required ConfirmationMethod confirmationMethod,
    String? email,
    String? phone,
  }) async {
    try {
      await _resendConfirmationUseCase(
        confirmationMethod: confirmationMethod,
        email: email,
        phone: phone,
      );
      emit(const AuthState.message('Confirmation resent.'));
    } catch (e) {
      emit(AuthState.error(_toUserMessage(e)));
    }
  }

  Future<void> logout() async {
    try {
      await _logoutUseCase();
    } catch (_) {
      // Keep mobile logout resilient: local session is still cleared in repository finally block.
    }
  }

  String _toUserMessage(Object error) {
    final raw = error.toString();
    if (raw.startsWith('Exception: ')) {
      return raw.substring('Exception: '.length).trim();
    }
    return raw;
  }
}
