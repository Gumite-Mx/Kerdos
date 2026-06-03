import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kerdos/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:kerdos/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';
import 'package:kerdos/core/errors/failures.dart';
import 'package:kerdos/features/auth/domain/repositories/auth_repository.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_router_bridge.dart';
import 'package:kerdos/supabase/supabase_client.dart';

final authDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSource(supabase);
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dataSource = ref.watch(authDataSourceProvider);
  return AuthRepositoryImpl(dataSource);
});

final authStateProvider = StreamProvider<AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return repository.authState;
});

final currentUserProvider = Provider<UserEntity?>((ref) {
  final authState = ref.watch(authNotifierProvider);
  if (authState is AuthAuthenticated) {
    return authState.user;
  }
  return null;
});

final authNotifierProvider = StateNotifierProvider<AuthNotifier, AuthState>((
  ref,
) {
  final repository = ref.watch(authRepositoryProvider);
  final notifier = AuthNotifier(repository);

  ref.listen(authStateProvider, (_, next) {
    final state = next.valueOrNull;
    if (state is AuthAuthenticated) {
      notifier.emitAuthenticated(state.user);
    } else if (state is AuthUnauthenticated) {
      notifier.emitUnauthenticated();
    } else if (state is AuthError) {
      notifier.state = AuthError(state.failure);
    }
  });

  return notifier;
});

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthUnauthenticated()) {
    updateAuthState(state);
    _checkSession();
  }

  @override
  set state(AuthState value) {
    super.state = value;
    updateAuthState(value);
  }

  Future<void> _checkSession() async {
    state = const AuthLoading();
    final user = await _repository.getCurrentSession();
    if (user != null) {
      state = AuthAuthenticated(user);
    } else {
      state = const AuthUnauthenticated();
    }
  }

  Future<void> signInWithGoogle() async {
    state = const AuthLoading();
    try {
      await _repository.signInWithGoogle();
    } catch (e) {
      final msg =
          e is AuthFailure ? e.message : 'Error al iniciar sesión con Google';
      state = AuthError(ServerFailure(msg));
    }
  }

  void emitAuthenticated(UserEntity user) {
    state = AuthAuthenticated(user);
  }

  void updateUser(UserEntity user) {
    state = AuthAuthenticated(user);
  }

  Future<void> refreshUser() async {
    final user = await _repository.getCurrentSession();
    if (user != null) {
      state = AuthAuthenticated(user);
    }
  }

  void emitUnauthenticated() {
    state = const AuthUnauthenticated();
  }

  Future<void> signOut() async {
    state = const AuthLoading();
    await _repository.signOut();
    state = const AuthUnauthenticated();
  }
}
