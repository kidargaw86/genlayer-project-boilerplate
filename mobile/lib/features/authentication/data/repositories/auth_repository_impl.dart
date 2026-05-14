import 'package:mobile/core/api_client.dart';
import 'package:mobile/core/session_store.dart';
import 'package:mobile/features/authentication/data/data_sources/auth_remote_data_source.dart';
import 'package:mobile/features/authentication/data/models/user.dart';
import 'package:mobile/features/authentication/domain/entities/confirmation_method.dart';
import 'package:mobile/features/authentication/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(ApiClient api, this._sessionStore)
    : _remote = AuthRemoteDataSource(api);

  final SessionStore _sessionStore;
  final AuthRemoteDataSource _remote;

  @override
  Future<(User user, String token)> login(String email, String password) async {
    final response = await _remote.login(email, password);

    if ((response['success'] as bool?) != true) {
      throw Exception(
        _extractApiErrorMessage(response, fallback: 'Login failed.'),
      );
    }

    final data = response['data'] as Map<String, dynamic>? ?? {};
    final userJson = data['user'] as Map<String, dynamic>? ?? {};
    final user = User.fromJson(userJson);
    final token = data['token']?.toString() ?? '';
    if (token.isEmpty) {
      throw Exception('Login token was not returned.');
    }

    await _sessionStore.saveTokens(
      accessToken: token,
      refreshToken: data['refresh_token']?.toString(),
    );

    return (user, token);
  }

  @override
  Future<User> fetchCurrentUser() async {
    final response = await _remote.fetchCurrentUser();

    if ((response['success'] as bool?) != true) {
      throw Exception(
        _extractApiErrorMessage(
          response,
          fallback: 'Could not load your profile.',
        ),
      );
    }

    final data = response['data'];
    if (data is! Map<String, dynamic>) {
      throw Exception('Unexpected profile response.');
    }

    return User.fromJson(data);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await _remote.changePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );

    if ((response['success'] as bool?) != true) {
      throw Exception(
        _extractApiErrorMessage(response, fallback: 'Password change failed.'),
      );
    }
  }

  @override
  Future<RegisterResult> register({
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
    final response = await _remote.register(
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

    if ((response['success'] as bool?) == true) {
      return RegisterResult(
        success: true,
        message: response['message']?.toString(),
        pendingMethod: confirmationMethod,
        pendingEmail: email,
        pendingPhone: phone,
      );
    }

    final data = response['data'];
    if (data is Map<String, dynamic>) {
      final method = data['confirmation_type']?.toString();
      if (method == 'phone' || method == 'email') {
        return RegisterResult(
          success: false,
          alreadyRegisteredPending: true,
          message: response['message']?.toString(),
          pendingMethod:
              method == 'phone'
                  ? ConfirmationMethod.phone
                  : ConfirmationMethod.email,
          pendingEmail: data['email']?.toString(),
          pendingPhone: data['phone']?.toString(),
        );
      }
    }

    return RegisterResult(
      success: false,
      message: _extractApiErrorMessage(
        response,
        fallback: 'Registration failed.',
      ),
    );
  }

  @override
  Future<bool> verifyPhone(String phone, String otp) async {
    final response = await _remote.verifyPhone(phone, otp);

    if ((response['success'] as bool?) != true) {
      throw Exception(
        _extractApiErrorMessage(
          response,
          fallback: 'Phone verification failed.',
        ),
      );
    }

    return (response['success'] as bool?) == true;
  }

  @override
  Future<void> resendConfirmation({
    required ConfirmationMethod confirmationMethod,
    String? email,
    String? phone,
  }) async {
    final response = await _remote.resendConfirmation(
      confirmationMethod: confirmationMethod,
      email: email,
      phone: phone,
    );

    if ((response['success'] as bool?) != true) {
      throw Exception(
        _extractApiErrorMessage(
          response,
          fallback: 'Resend confirmation failed.',
        ),
      );
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _remote.logout();
    } finally {
      await _sessionStore.clearAllTokens();
    }
  }

  String _extractApiErrorMessage(
    Map<String, dynamic> response, {
    required String fallback,
  }) {
    final errors = response['errors'];
    if (errors is Map<String, dynamic>) {
      final lines = <String>[];
      for (final value in errors.values) {
        if (value is List) {
          for (final item in value) {
            final text = item?.toString().trim();
            if (text != null && text.isNotEmpty) {
              lines.add(text);
            }
          }
        }
      }
      if (lines.isNotEmpty) {
        return lines.join('\n');
      }
    }

    final message = response['message']?.toString();
    if (message != null && message.trim().isNotEmpty) {
      return message;
    }

    return fallback;
  }
}
