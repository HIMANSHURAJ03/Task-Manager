import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:task_manager/data/repositories/auth_service.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthSignInRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [
    email,
    password,
  ];
}

class AuthRegisterRequested extends AuthEvent {
  final String email;
  final String password;

  const AuthRegisterRequested({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [
    email,
    password,
  ];
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthState extends Equatable {
  final bool loading;
  final bool authenticated;
  final String? email;
  final String? error;

  const AuthState({
    this.loading = false,
    this.authenticated = false,
    this.email,
    this.error,
  });

  AuthState copyWith({
    bool? loading,
    bool? authenticated,
    String? email,
    String? error,
    bool clearEmail = false,
    bool clearError = false,
  }) {
    return AuthState(
      loading: loading ?? this.loading,
      authenticated: authenticated ?? this.authenticated,
      email: clearEmail ? null : email ?? this.email,
      error: clearError ? null : error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [
    loading,
    authenticated,
    email,
    error,
  ];
}

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService service;

  AuthBloc(this.service) : super(const AuthState()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignInRequested);
    on<AuthRegisterRequested>(_onRegisterRequested);
    on<AuthSignOutRequested>(_onSignOutRequested);
  }

  void _onStarted(
      AuthStarted event,
      Emitter<AuthState> emit,
      ) {
    final user = service.currentUser;

    emit(
      AuthState(
        authenticated: user != null,
        email: user?.email,
      ),
    );
  }

  Future<void> _onSignInRequested(
      AuthSignInRequested event,
      Emitter<AuthState> emit,
      ) async {
    await _authenticate(
      action: () {
        return service.signIn(
          event.email,
          event.password,
        );
      },
      emit: emit,
    );
  }

  Future<void> _onRegisterRequested(
      AuthRegisterRequested event,
      Emitter<AuthState> emit,
      ) async {
    await _authenticate(
      action: () {
        return service.register(
          event.email,
          event.password,
        );
      },
      emit: emit,
    );
  }

  Future<void> _authenticate({
    required Future<UserCredential> Function() action,
    required Emitter<AuthState> emit,
  }) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
      ),
    );

    try {
      final result = await action();

      emit(
        state.copyWith(
          loading: false,
          authenticated: true,
          email: result.user?.email,
          clearError: true,
        ),
      );
    } catch (error) {
      emit(
        state.copyWith(
          loading: false,
          authenticated: false,
          error: _friendlyError(error),
        ),
      );
    }
  }

  Future<void> _onSignOutRequested(
      AuthSignOutRequested event,
      Emitter<AuthState> emit,
      ) async {
    emit(
      state.copyWith(
        loading: true,
        clearError: true,
      ),
    );

    try {
      await service.signOut();

      emit(const AuthState());
    } catch (_) {
      emit(
        state.copyWith(
          loading: false,
          error: 'Unable to sign out. Please try again.',
        ),
      );
    }
  }

  String _friendlyError(Object error) {
    final message = error.toString().toLowerCase();

    if (message.contains('user-not-found') ||
        message.contains('wrong-password') ||
        message.contains('invalid-credential')) {
      return 'Incorrect email or password.';
    }

    if (message.contains('email-already-in-use')) {
      return 'This email is already registered.';
    }

    if (message.contains('weak-password')) {
      return 'Password should contain at least 6 characters.';
    }

    if (message.contains('invalid-email')) {
      return 'Please enter a valid email address.';
    }

    if (message.contains('network-request-failed')) {
      return 'Network unavailable. Please check your connection.';
    }

    if (message.contains('too-many-requests')) {
      return 'Too many attempts. Please try again later.';
    }

    if (message.contains('user-disabled')) {
      return 'This account has been disabled.';
    }

    return 'Authentication failed. Please try again.';
  }
}