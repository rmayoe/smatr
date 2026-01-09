part of 'auth_bloc.dart';

class AuthState extends Equatable {
  final CubitStatus status;
  final AuthStatus authStatus;
  final AuthUser? user;
  final String? errorMessage;

  const AuthState({
    required this.status,
    required this.authStatus,
    this.user,
    this.errorMessage,
  });

  @override
  List<Object?> get props => [status, authStatus, user, errorMessage];

  AuthState copyWith({
    CubitStatus? status,
    AuthStatus? authStatus,
    AuthUser? user,
    String? errorMessage,
  }) {
    return AuthState(
      status: status ?? this.status,
      authStatus: authStatus ?? this.authStatus,
      user: user ?? this.user,
      errorMessage: errorMessage,
    );
  }
}
