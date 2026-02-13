part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object?> get props => [];
}

class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

class AuthLoginWithEmail extends AuthEvent {
  final String email;
  final String password;
  const AuthLoginWithEmail({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthSignUpWithEmail extends AuthEvent {
  final String email;
  final String password;
  const AuthSignUpWithEmail({required this.email, required this.password});
  @override
  List<Object?> get props => [email, password];
}

class AuthLoginWithGoogle extends AuthEvent {
  const AuthLoginWithGoogle();
}

class AuthForgotPassword extends AuthEvent {
  final String email;
  const AuthForgotPassword({required this.email});
  @override
  List<Object?> get props => [email];
}

class AuthLogout extends AuthEvent {
  const AuthLogout();
}
