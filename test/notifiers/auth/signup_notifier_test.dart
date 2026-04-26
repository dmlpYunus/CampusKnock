import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';

import 'package:campusknock/presentation/auth/signup/signup_notifier.dart';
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

  group('SignupNotifier Tests (Unit)', () {
    test('signUp triggers Loading then completes with Data on success', () async {
      final container = makeContainer();
      final notifier = container.read(signupNotifierProvider.notifier);

      when(() => mockAuthRepo.signUp(
            firstName: 'Yunus',
            lastName: 'Emre',
            email: 'y@example.com',
            password: 'Pass1',
            studentNumber: '123456',
            departmentId: 'dept1',
          )).thenAnswer((_) async => const UserModel(
             uid: 'u1',
             firstName: 'Yunus',
             lastName: 'Emre',
             email: 'y@example.com',
             role: UserRole.student,
          ));

      final states = <AsyncValue<void>>[];
      container.listen(
        signupNotifierProvider,
        (_, state) => states.add(state),
        fireImmediately: true,
      );

      await container.read(signupNotifierProvider.future);
      states.clear();
      states.add(container.read(signupNotifierProvider));

      await notifier.signUp(
        firstName: 'Yunus',
        lastName: 'Emre',
        email: 'y@example.com',
        password: 'Pass1',
        studentNumber: '123456',
        departmentId: 'dept1',
      );

      expect(states[0], isA<AsyncData<void>>());
      expect(states[1], isA<AsyncLoading<void>>());
      expect(states[2], isA<AsyncData<void>>());

      verify(() => mockAuthRepo.signUp(
            firstName: 'Yunus',
            lastName: 'Emre',
            email: 'y@example.com',
            password: 'Pass1',
            studentNumber: '123456',
            departmentId: 'dept1',
          )).called(1);
    });

    test('signUp updates state strictly to AsyncError on rejection', () async {
      final container = makeContainer();
      final notifier = container.read(signupNotifierProvider.notifier);

      when(() => mockAuthRepo.signUp(
            firstName: 'Yunus',
            lastName: 'Emre',
            email: 'bad@example.com',
            password: 'Pass1',
            studentNumber: '123456',
            departmentId: 'dept1',
          )).thenThrow(Exception('email-already-in-use'));

      final states = <AsyncValue<void>>[];
      container.listen(
        signupNotifierProvider,
        (_, state) => states.add(state),
        fireImmediately: true,
      );

      await container.read(signupNotifierProvider.future);
      states.clear();
      states.add(container.read(signupNotifierProvider));

      await notifier.signUp(
        firstName: 'Yunus',
        lastName: 'Emre',
        email: 'bad@example.com',
        password: 'Pass1',
        studentNumber: '123456',
        departmentId: 'dept1',
      );

      expect(states[0], isA<AsyncData<void>>());
      expect(states[1], isA<AsyncLoading<void>>());
      expect(states[2], isA<AsyncError<void>>());
      
      final errorState = states[2] as AsyncError;
      expect(errorState.error.toString(), contains('email-already-in-use'));
    });
  });
}
