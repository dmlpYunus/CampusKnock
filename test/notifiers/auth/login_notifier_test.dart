import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campusknock/presentation/auth/login/login_notifier.dart';
import 'package:campusknock/data/repositories/auth_repository.dart';
import 'package:campusknock/presentation/shared/providers/repository_providers.dart';
import 'package:campusknock/data/models/user_model.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepo;

  setUp(() {
    mockAuthRepo = MockAuthRepository();
  });

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(mockAuthRepo),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('LoginNotifier Tests (Unit)', () {
    test('initial state is AsyncData(null)', () async {
      final container = makeContainer();
      
      await container.read(loginNotifierProvider.future);
      final state = container.read(loginNotifierProvider);
      expect(state, isA<AsyncData<void>>());
    });

    test('signIn triggers Loading then completes with Data on success', () async {
      final container = makeContainer();
      final notifier = container.read(loginNotifierProvider.notifier);

      when(() => mockAuthRepo.signIn(
            email: 'user@test.com',
            password: 'password123',
          )).thenAnswer((_) async => const UserModel(
             uid: 'u1',
             firstName: 'Ad',
             lastName: 'Soyad',
             email: 'user@test.com',
             role: UserRole.student,
          ));

      // Capture states sequentially
      final states = <AsyncValue<void>>[];
      container.listen(
        loginNotifierProvider,
        (_, state) => states.add(state),
        fireImmediately: true,
      );

      // Start the action
      await container.read(loginNotifierProvider.future);
      states.clear();
      states.add(container.read(loginNotifierProvider));

      await notifier.signIn(email: 'user@test.com', password: 'password123');

      // The flow should be: AsyncData (initial) -> AsyncLoading -> AsyncData
      expect(states[0], isA<AsyncData<void>>());
      expect(states[1], isA<AsyncLoading<void>>());
      expect(states[2], isA<AsyncData<void>>());

      verify(() => mockAuthRepo.signIn(
            email: 'user@test.com',
            password: 'password123',
          )).called(1);
    });

    test('signIn transitions to AsyncError on failed API call', () async {
      final container = makeContainer();
      final notifier = container.read(loginNotifierProvider.notifier);

      when(() => mockAuthRepo.signIn(
            email: 'user@test.com',
            password: 'wrong',
          )).thenThrow(Exception('wrong-password'));

      final states = <AsyncValue<void>>[];
      container.listen(
        loginNotifierProvider,
        (_, state) => states.add(state),
        fireImmediately: true,
      );

      await container.read(loginNotifierProvider.future);
      states.clear();
      states.add(container.read(loginNotifierProvider));

      await notifier.signIn(email: 'user@test.com', password: 'wrong');

      // The flow should be: AsyncData -> AsyncLoading -> AsyncError
      expect(states[0], isA<AsyncData<void>>());
      expect(states[1], isA<AsyncLoading<void>>());
      expect(states[2], isA<AsyncError<void>>());
      
      final errorState = states[2] as AsyncError;
      expect(errorState.error.toString(), contains('wrong-password'));

      verify(() => mockAuthRepo.signIn(
            email: 'user@test.com',
            password: 'wrong',
          )).called(1);
    });
  });
}
