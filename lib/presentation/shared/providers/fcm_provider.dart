import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/services/fcm_service.dart';
import '../../../data/models/user_model.dart';
import 'auth_providers.dart';
import 'repository_providers.dart';

/// Watches auth state and initialises / tears down [FcmService] accordingly.
/// Watch this provider from the root app widget to keep it alive.
final fcmInitializerProvider = Provider<void>((ref) {
  ref.listen<AsyncValue<UserModel?>>(currentUserProvider, (prev, next) {
    final prevUser = prev?.asData?.value;
    final nextUser = next.asData?.value;

    if (nextUser != null && prevUser == null) {
      unawaited(FcmService.initialize(
        uid: nextUser.uid,
        userRepository: ref.read(userRepositoryProvider),
        router: ref.read(routerProvider),
      ));
    } else if (nextUser == null && prevUser != null) {
      unawaited(FcmService.dispose());
    }
  });

  // Handle cold-start when the user is already logged in
  final user = ref.read(currentUserProvider).asData?.value;
  if (user != null && !FcmService.isInitialized) {
    unawaited(Future.microtask(() => FcmService.initialize(
          uid: user.uid,
          userRepository: ref.read(userRepositoryProvider),
          router: ref.read(routerProvider),
        )));
  }
});
