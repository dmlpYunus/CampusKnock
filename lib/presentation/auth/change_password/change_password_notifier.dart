import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../shared/providers/repository_providers.dart';

final changePasswordNotifierProvider =
    AsyncNotifierProvider<ChangePasswordNotifier, void>(
  ChangePasswordNotifier.new,
);

class ChangePasswordNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _repo.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      ),
    );
    state = result;
    return result is AsyncData;
  }
}
