import 'package:flutter_test/flutter_test.dart';
import 'package:kerdos/core/errors/failures.dart';
import 'package:kerdos/features/auth/domain/entities/user.dart';
import 'package:kerdos/features/auth/domain/repositories/auth_repository.dart';
import 'package:kerdos/features/auth/presentation/providers/auth_provider.dart';
import 'package:mocktail/mocktail.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepository;
  late AuthNotifier notifier;

  final testUser = UserEntity(
    id: 'user-1',
    nombre: 'Test User',
    email: 'test@example.com',
  );

  setUp(() {
    mockRepository = MockAuthRepository();
    notifier = AuthNotifier(mockRepository);
  });

  group('AuthNotifier', () {
    test('initial state is AuthUnauthenticated when no session', () async {
      when(() => mockRepository.getCurrentSession())
          .thenAnswer((_) async => null);

      notifier = AuthNotifier(mockRepository);

      await pumpEventQueue();
      expect(notifier.state, isA<AuthUnauthenticated>());
    });

    test('initial state is AuthAuthenticated when session exists', () async {
      when(() => mockRepository.getCurrentSession())
          .thenAnswer((_) async => testUser);

      notifier = AuthNotifier(mockRepository);

      await pumpEventQueue();

      final state = notifier.state;
      expect(state, isA<AuthAuthenticated>());
      expect((state as AuthAuthenticated).user, equals(testUser));
    });

    test('signInWithGoogle sets AuthAuthenticated on success', () async {
      when(() => mockRepository.getCurrentSession())
          .thenAnswer((_) async => null);
      when(() => mockRepository.signInWithGoogle())
          .thenAnswer((_) async => testUser);

      notifier = AuthNotifier(mockRepository);
      await pumpEventQueue();

      await notifier.signInWithGoogle();

      final state = notifier.state;
      expect(state, isA<AuthAuthenticated>());
      expect((state as AuthAuthenticated).user, equals(testUser));
    });

    test('signInWithGoogle sets AuthError on failure', () async {
      when(() => mockRepository.getCurrentSession())
          .thenAnswer((_) async => null);
      when(() => mockRepository.signInWithGoogle())
          .thenThrow(AuthFailure('Error de prueba'));

      notifier = AuthNotifier(mockRepository);
      await pumpEventQueue();

      await notifier.signInWithGoogle();

      final state = notifier.state;
      expect(state, isA<AuthError>());
      expect((state as AuthError).failure, isA<ServerFailure>());
    });

    test('signOut sets AuthUnauthenticated', () async {
      when(() => mockRepository.getCurrentSession())
          .thenAnswer((_) async => testUser);
      when(() => mockRepository.signOut()).thenAnswer((_) async => {});

      notifier = AuthNotifier(mockRepository);
      await pumpEventQueue();

      await notifier.signOut();

      expect(notifier.state, isA<AuthUnauthenticated>());
    });

    test('signInWithGoogle sets AuthLoading while in progress', () async {
      when(() => mockRepository.getCurrentSession())
          .thenAnswer((_) async => null);
      when(() => mockRepository.signInWithGoogle())
          .thenAnswer((_) async => testUser);

      notifier = AuthNotifier(mockRepository);
      await pumpEventQueue();

      final futures = Future.wait([
        notifier.signInWithGoogle(),
      ]);

      expect(notifier.state, isA<AuthLoading>());
      await futures;
    });
  });
}
