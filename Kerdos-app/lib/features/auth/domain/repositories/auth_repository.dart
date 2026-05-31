import 'package:kerdos/core/errors/failures.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';

abstract class AuthRepository {
  Future<bool> signInWithGoogle();
  Future<void> signOut();
  Future<UserEntity?> getCurrentSession();
  Stream<AuthState> get authState;
}

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final UserEntity user;
  const AuthAuthenticated(this.user);

  @override
  bool operator ==(Object other) =>
      other is AuthAuthenticated && other.user == user;

  @override
  int get hashCode => user.hashCode;
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final Failure failure;
  const AuthError(this.failure);
}
