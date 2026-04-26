import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/models/department_model.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../shared/providers/repository_providers.dart';

final signupNotifierProvider =
    AsyncNotifierProvider<SignupNotifier, void>(SignupNotifier.new);

class SignupNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<void> signUp({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String studentNumber,
    String? departmentId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => _repo.signUp(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        studentNumber: studentNumber,
        departmentId: departmentId,
      ),
    );
  }
}

final departmentsForSignupProvider =
    FutureProvider<List<DepartmentModel>>((ref) {
  return ref.watch(departmentRepositoryProvider).getDepartments();
});
