import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../data/models/user_model.dart';
import 'datasource_providers.dart';
import 'repository_providers.dart';

/// Locale used on login/signup screens (before the user is authenticated)
final guestLocaleProvider = StateProvider<Locale>((_) => const Locale('tr'));

/// Theme mode used on login/signup screens (before the user is authenticated)
final guestThemeModeProvider = StateProvider<ThemeMode>((_) => ThemeMode.system);

/// Raw Firebase auth state
final firebaseAuthStateProvider = StreamProvider<User?>(
  (ref) => ref.watch(authDatasourceProvider).authStateChanges,
);

/// Current logged-in UserModel (null if not signed in)
final currentUserProvider = StreamProvider<UserModel?>(
  (ref) {
    final authState = ref.watch(firebaseAuthStateProvider);
    debugPrint('[AUTH] currentUserProvider rebuild — authState isLoading=${authState.isLoading}, hasValue=${authState.hasValue}, user=${authState.asData?.value?.uid}');
    return authState.when(
      data: (user) {
        if (user == null) {
          debugPrint('[AUTH] → Stream.value(null) because user is null');
          return Stream.value(null);
        }
        debugPrint('[AUTH] → watchUser(${user.uid})');
        return ref.watch(userRepositoryProvider).watchUser(user.uid);
      },
      loading: () {
        debugPrint('[AUTH] → Stream.value(null) because authState is loading');
        return Stream.value(null);
      },
      error: (e, _) {
        debugPrint('[AUTH] → Stream.value(null) because authState error: $e');
        return Stream.value(null);
      },
    );
  },
);

/// Convenience: is user logged in?
final isAuthenticatedProvider = Provider<bool>(
  (ref) => ref.watch(currentUserProvider).asData?.value != null,
);
