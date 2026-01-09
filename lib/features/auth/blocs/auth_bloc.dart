import 'package:practae/di.dart';
import 'package:practae/enums/cubit_status.dart';
import 'package:practae/shared/authentication/auth_service.dart';
import 'package:practae/shared/authentication/auth_status.dart';
import 'package:practae/shared/authentication/auth_user.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'auth_state.dart';

class AuthBloc extends Cubit<AuthState> {
  AuthBloc()
      : super(const AuthState(
          status: CubitStatus.initial,
          authStatus: AuthStatus.unauthenticated,
          user: null,
        )) {
    resolve();
  }

  final _authService = gi<AuthService>();

  Future<void> resolve() async {
    emit(state.copyWith(status: CubitStatus.loading));
    final isAuthenticated = await _authService.isAuthenticated;
    if (isAuthenticated) {
      final user = await _getCurrentUser();
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.authenticated,
          user: user,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.unauthenticated,
          user: null,
        ),
      );
    }
  }

  Future<void> signIn(String email, String password) async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      await _authService.signIn(email, password);
      final user = await _getCurrentUser();
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.authenticated,
          user: user,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> signUp(String email, String password) async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      await _authService.signUp(email, password);
      final user = await _getCurrentUser();
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.authenticated,
          user: user,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> signInWithGoogle() async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      await _authService.signInWithGoogle();
      final user = await _getCurrentUser();
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.authenticated,
          user: user,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> signInWithApple() async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      await _authService.signInWithApple();
      final user = await _getCurrentUser();
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.authenticated,
          user: user,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> signInAnonymously() async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      await _authService.signInAnonymously();
      final user = await _getCurrentUser();
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.authenticated,
          user: user,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> signOut() async {
    emit(state.copyWith(status: CubitStatus.loading));
    try {
      await _authService.signOut();
      emit(
        state.copyWith(
          status: CubitStatus.success,
          authStatus: AuthStatus.unauthenticated,
          user: null,
        ),
      );
    } catch (e) {
      emit(state.copyWith(status: CubitStatus.error, errorMessage: e.toString()));
    }
  }

  Future<AuthUser?> _getCurrentUser() async {
    final currentUser = await _authService.onAuthUserChanges.first;
    return currentUser;
  }
}
