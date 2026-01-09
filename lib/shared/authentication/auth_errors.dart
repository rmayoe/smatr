import 'package:firebase_auth/firebase_auth.dart';
import 'package:recase/recase.dart';

class AuthError {
  const AuthError(this.code, this.message);

  final String code;
  final String message;

  // signInWithEmailAndPassword
  static const wrongPassword = AuthError('wrongPassword', 'Wrong password.');
  static const invalidEmail = AuthError('invalidEmail', 'Please enter a valid email.');
  static const userDisabled = AuthError('userDisabled', 'Account is disabled.');
  static const userNotFound = AuthError('userNotFound', 'Account does not exist.');

  // createUserWithEmailAndPassword
  static const emailAlreadyInUse = AuthError('emailAlreadyInUse', 'Email is already in use.');
  static const operationNotAllowed = AuthError('operationNotAllowed', 'Operation not allowed.');
  static const weakPassword = AuthError('weakPassword', 'Password is too weak.');

  // signInWithCredential
  static const accountExistsWithDifferentCredential = AuthError(
    'accountExistsWithDifferentCredential',
    'An account with the provided email was registered with a different sign-in method',
  );
  static const invalidCredential = AuthError('invalidCredential', 'Incorrect credential.');
  static const invalidVerificationCode =
      AuthError('invalidVerificationCode', 'Invalid verification code');
  static const invalidVerificationId =
      AuthError('invalidVerificationId', 'Invalid verification ID');

  // reauthenticateWithCredential
  static const userMismatch = AuthError('userMismatch', 'Your details could not be confirmed.');

  // signInWithEmailLink
  static const expiredActionCode = AuthError('expiredActionCode', 'Action code has expired.');

  // linkWithCredential
  static const providerAlreadyLinked =
      AuthError('providerAlreadyLinked', 'Account already exists.');
  static const credentialAlreadyInUse =
      AuthError('credentialAlreadyInUse', 'Account already exists');

  // MFA
  static const mfaNotSupported = AuthError('mfaNotSupported', '');

  // google_sign_in
  static const aborted = AuthError('aborted', 'Log in aborted.');

  // General
  static const unauthenticated = AuthError('unauthenticated', 'Unauthenticated');
  static const unknown = AuthError('unknown', 'An unknown error occurred.');

  static const _errors = [
    wrongPassword,
    invalidEmail,
    userDisabled,
    userNotFound,
    emailAlreadyInUse,
    operationNotAllowed,
    weakPassword,
    accountExistsWithDifferentCredential,
    invalidCredential,
    invalidVerificationCode,
    invalidVerificationId,
    userMismatch,
    expiredActionCode,
    providerAlreadyLinked,
    credentialAlreadyInUse,
    mfaNotSupported,
    aborted,
  ];
}

extension FirebaseAuthExceptionX on FirebaseAuthException {
  AuthError toAuthError() => AuthError._errors
      .firstWhere((e) => e.code == code.camelCase, orElse: () => AuthError.unknown);
}
