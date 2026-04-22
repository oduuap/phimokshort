import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class CheckAuthEvent extends AuthEvent {
  const CheckAuthEvent();
}

class SignInEvent extends AuthEvent {
  final String username;
  final String password;

  const SignInEvent({required this.username, required this.password});

  @override
  List<Object?> get props => [username, password];
}

class SignUpEvent extends AuthEvent {
  final String username;
  final String password;
  final String fullName;
  final String email;

  const SignUpEvent({
    required this.username,
    required this.password,
    required this.fullName,
    required this.email,
  });

  @override
  List<Object?> get props => [username, password, fullName, email];
}

class LogoutEvent extends AuthEvent {
  const LogoutEvent();
}
