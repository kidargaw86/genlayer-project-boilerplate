import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:mobile/features/authentication/data/models/user.dart';
import 'package:mobile/features/authentication/domain/entities/confirmation_method.dart';

part 'auth_state.freezed.dart';

@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = _Initial;

  const factory AuthState.loading() = _Loading;

  const factory AuthState.authenticated({
    required User user,
    required String token,
  }) = _Authenticated;

  const factory AuthState.registrationNextStep({
    required ConfirmationMethod confirmationMethod,
    String? email,
    String? phone,
    @Default(false) bool alreadyRegisteredPendingConfirmation,
  }) = _RegistrationNextStep;

  const factory AuthState.verificationSuccess() = _VerificationSuccess;

  const factory AuthState.message(String message) = _Message;

  const factory AuthState.error(String message) = _Error;
}
