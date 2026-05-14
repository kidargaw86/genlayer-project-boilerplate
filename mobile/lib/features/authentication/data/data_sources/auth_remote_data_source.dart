import 'package:mobile/core/api_client.dart';
import 'package:mobile/features/authentication/domain/entities/confirmation_method.dart';

class AuthRemoteDataSource {
  AuthRemoteDataSource(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> login(String email, String password) {
    return _api.post('/api/auth/login', {
      'email': email,
      'password': password,
    });
  }

  Future<Map<String, dynamic>> fetchCurrentUser() {
    return _api.get('/api/auth/me', withAuth: true);
  }

  Future<Map<String, dynamic>> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) {
    return _api.put(
      '/api/auth/password',
      {
        'current_password': currentPassword,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
      withAuth: true,
    );
  }

  Future<Map<String, dynamic>> register({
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
  }) {
    return _api.post('/api/auth/register', {
      'name': name,
      'email': email,
      'confirm_email': confirmEmail,
      'phone': phone,
      'role': role,
      'client_type': clientType,
      'confirmation_type': confirmationMethod.name,
      'accepted_terms': acceptedTerms,
      'password': password,
      'password_confirmation': passwordConfirmation,
    });
  }

  Future<Map<String, dynamic>> verifyPhone(String phone, String otp) {
    return _api.post('/api/auth/verify-phone', {
      'phone': phone,
      'otp': otp,
    });
  }

  Future<Map<String, dynamic>> resendConfirmation({
    required ConfirmationMethod confirmationMethod,
    String? email,
    String? phone,
  }) {
    final payload = <String, dynamic>{
      'confirmation_type': confirmationMethod.name,
    };
    if (email != null) payload['email'] = email;
    if (phone != null) payload['phone'] = phone;
    return _api.post('/api/auth/resend-confirmation', payload);
  }

  Future<Map<String, dynamic>> refresh(String refreshToken) {
    return _api.post('/api/auth/refresh', {
      'refresh_token': refreshToken,
    });
  }

  Future<Map<String, dynamic>> logout() {
    return _api.post('/api/auth/logout', {}, withAuth: true);
  }
}
