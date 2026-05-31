import 'package:kerdos/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';
import 'package:kerdos/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource _remoteDataSource;

  AuthRepositoryImpl(this._remoteDataSource);

  @override
  Future<bool> signInWithGoogle() {
    return _remoteDataSource.signInWithGoogle();
  }

  @override
  Future<void> signOut() {
    return _remoteDataSource.signOut();
  }

  @override
  Future<UserEntity?> getCurrentSession() {
    return _remoteDataSource.getCurrentSession();
  }

  @override
  Stream<AuthState> get authState {
    return _remoteDataSource.onAuthChange.map((user) {
      if (user != null) {
        return AuthAuthenticated(user) as AuthState;
      }
      return const AuthUnauthenticated();
    });
  }
}
