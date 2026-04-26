import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../shared/providers/repository_providers.dart';

final forgotPasswordNotifierProvider =
    AsyncNotifierProvider<ForgotPasswordNotifier, void>(
  ForgotPasswordNotifier.new,
);

class ForgotPasswordNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {}

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  /// Returns true if email was sent successfully
  Future<bool> sendReset(String email) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(
      () => _repo.sendPasswordReset(email),
    );
    state = result;
    return result is AsyncData;
  }
}
