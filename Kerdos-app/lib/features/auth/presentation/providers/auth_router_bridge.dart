import 'package:flutter/foundation.dart';
import 'package:kerdos/features/auth/domain/repositories/auth_repository.dart';

AuthState _lastAuthState = const AuthInitial();
final authChangeNotifier = ChangeNotifier();

AuthState get currentAuthState => _lastAuthState;

void updateAuthState(AuthState state) {
  _lastAuthState = state;
  authChangeNotifier.notifyListeners();
}
