import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../services/auth_repository.dart';
import '../../services/user_storage_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _authRepo;
  final UserStorageService _storage;

  AuthBloc({
    required AuthRepository authRepo,
    required UserStorageService storage,
  })  : _authRepo = authRepo,
        _storage = storage,
        super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheck);
    on<AuthLoginWithEmail>(_onLoginWithEmail);
    on<AuthSignUpWithEmail>(_onSignUp);
    on<AuthLoginWithGoogle>(_onGoogleLogin);
    on<AuthForgotPassword>(_onForgotPassword);
    on<AuthLogout>(_onLogout);
  }

  Future<void> _onAuthCheck(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = _authRepo.currentUser;
      if (user != null) {
        await _storage.setAuthUserId(user.uid);
        emit(AuthAuthenticated(user: user));
      } else {
        final lastUid = await _storage.getLastAuthUserId();
        if (lastUid != null) await _storage.setAuthUserId(null);
        emit(const AuthInitial());
      }
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLoginWithEmail(
    AuthLoginWithEmail event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepo.signInWithEmail(
        event.email,
        event.password,
      );
      if (user != null) {
        await _storage.setAuthUserId(user.uid);
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthInitial());
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_authRepo.getFirebaseAuthErrorMessage(e) ?? e.message ?? 'Login failed'));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onSignUp(
    AuthSignUpWithEmail event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepo.signUpWithEmail(
        event.email,
        event.password,
      );
      if (user != null) {
        await _storage.setAuthUserId(user.uid);
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthInitial());
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_authRepo.getFirebaseAuthErrorMessage(e) ?? e.message ?? 'Sign up failed'));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onGoogleLogin(
    AuthLoginWithGoogle event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepo.signInWithGoogle();
      if (user != null) {
        await _storage.setAuthUserId(user.uid);
        emit(AuthAuthenticated(user: user));
      } else {
        emit(const AuthInitial());
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_authRepo.getFirebaseAuthErrorMessage(e) ?? e.message ?? 'Google sign-in failed'));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onForgotPassword(
    AuthForgotPassword event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authRepo.sendPasswordResetEmail(event.email);
      emit(AuthForgotPasswordSuccess(event.email));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_authRepo.getFirebaseAuthErrorMessage(e) ?? e.message ?? 'Failed'));
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }

  Future<void> _onLogout(AuthLogout event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _authRepo.signOut();
      await _storage.setAuthUserId(null);
      emit(const AuthInitial());
    } catch (e) {
      emit(AuthError(e.toString()));
    }
  }
}
