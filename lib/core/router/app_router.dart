import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../services/fcm_service.dart';
import '../../data/models/appointment_model.dart';
import '../../data/models/user_model.dart';
import '../../presentation/auth/login/login_screen.dart';
import '../../presentation/auth/splash/splash_screen.dart';
import '../../presentation/auth/signup/signup_screen.dart';
import '../../presentation/auth/forgot_password/forgot_password_screen.dart';
import '../../presentation/auth/change_password/change_password_screen.dart';
import '../../presentation/shared/providers/auth_providers.dart';
import '../../presentation/shared/providers/repository_providers.dart';
import '../../presentation/shared/screens/appointment_detail_screen.dart';
import '../../presentation/student/home/student_shell.dart';
import '../../presentation/instructor/home/instructor_shell.dart';
import '../../presentation/admin/home/admin_shell.dart';

// Route names
class AppRoutes {
  static const splash = '/splash';
  static const login = '/login';
  static const deactivated = '/deactivated';
  static const dbError = '/db-error';
  static const signup = '/signup';
  static const forgotPassword = '/forgot-password';
  static const studentHome = '/student';
  static const studentAppointments = '/student/appointments';
  static const studentPastAppointments = '/student/appointments/past';
  static const studentNewAppointment = '/student/appointments/new';
  static const studentAppointmentDetail = '/student/appointments/:id';
  static const studentProfile = '/student/profile';
  static const changePassword = '/change-password';
  static const instructorHome = '/instructor';
  static const instructorAppointments = '/instructor/appointments';
  static const instructorPastAppointments = '/instructor/appointments/past';
  static const instructorAppointmentDetail = '/instructor/appointments/:id';
  static const instructorAvailability = '/instructor/availability';
  static const instructorProfile = '/instructor/profile';
  static const adminHome = '/admin';
}

// Helper to build deep-link paths from a literal id value
extension AppRoutesX on AppRoutes {
  static String studentAppointment(String id) =>
      '/student/appointments/$id';
  static String instructorAppointment(String id) =>
      '/instructor/appointments/$id';
}

/// ChangeNotifier that GoRouter uses as refreshListenable.
/// Listens to [currentUserProvider] and notifies GoRouter whenever auth changes.
class _RouterNotifier extends ChangeNotifier {
  _RouterNotifier(Ref ref) {
    final userAsync = ref.read(currentUserProvider);
    _isLoading = userAsync.isLoading;
    _user = userAsync.asData?.value;
    _isFirebaseSignedIn =
        ref.read(firebaseAuthStateProvider).asData?.value != null;
    _hasFirestoreError =
        ref.read(currentUserProvider).hasError && _isFirebaseSignedIn;
    debugPrint('[ROUTER] init — isLoading=$_isLoading, user=${_user?.uid}, fbSignedIn=$_isFirebaseSignedIn');

    ref.listen<AsyncValue<UserModel?>>(currentUserProvider, (_, next) {
      _isLoading = next.isLoading;
      _user = next.asData?.value;
      _hasFirestoreError = next.hasError && _isFirebaseSignedIn;
      debugPrint('[ROUTER] currentUser listen → isLoading=$_isLoading, user=${_user?.uid}, hasError=${next.hasError}');
      notifyListeners();
    });

    ref.listen(firebaseAuthStateProvider, (_, next) {
      _isFirebaseSignedIn = next.asData?.value != null;
      if (!_isFirebaseSignedIn) _hasFirestoreError = false;
      debugPrint('[ROUTER] firebaseAuth listen → fbSignedIn=$_isFirebaseSignedIn, isLoading=${next.isLoading}');
      notifyListeners();
    });
  }

  UserModel? _user;
  bool _isLoading = true;
  bool _isFirebaseSignedIn = false;
  bool _hasFirestoreError = false;

  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  bool get hasFirestoreError => _hasFirestoreError;
}

final _routerNotifierProvider = Provider<_RouterNotifier>((ref) {
  return _RouterNotifier(ref);
});

// Provider used by FcmService – exposed here so the service can import a single file
// ignore: specify_nonobvious_property_types
final _appointmentByIdProvider =
    StreamProvider.autoDispose.family<AppointmentModel?, String>(
  (ref, id) => ref.watch(appointmentRepositoryProvider).watchAppointment(id),
);

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.read(_routerNotifierProvider);

  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: notifier,
    redirect: (context, state) {
      final user = notifier.user;
      final loc = state.matchedLocation;
      debugPrint('[ROUTER] redirect — loc=$loc, isLoading=${notifier.isLoading}, user=${user?.uid}, hasError=${notifier.hasFirestoreError}');

      if (notifier.isLoading) {
        return loc == AppRoutes.splash ? null : AppRoutes.splash;
      }

      final isAuthRoute = loc == AppRoutes.login ||
          loc == AppRoutes.signup ||
          loc == AppRoutes.forgotPassword;

      if (notifier.hasFirestoreError) {
        return loc == AppRoutes.dbError ? null : AppRoutes.dbError;
      }

      if (user == null) {
        return isAuthRoute ? null : AppRoutes.login;
      }

      // Deactivated users: send to deactivated screen regardless of route
      if (!user.isActive) {
        return loc == AppRoutes.deactivated ? null : AppRoutes.deactivated;
      }

      final isStudentRoute = loc.startsWith('/student');
      final isInstructorRoute = loc.startsWith('/instructor');
      final isAdminRoute = loc.startsWith('/admin');

      final isWrongShell = switch (user.role) {
        UserRole.student => isInstructorRoute || isAdminRoute,
        UserRole.instructor => isStudentRoute || isAdminRoute,
        UserRole.admin => isStudentRoute || isInstructorRoute,
      };

      if (isAuthRoute || loc == AppRoutes.splash || loc == AppRoutes.deactivated || isWrongShell) {
        return switch (user.role) {
          UserRole.student => AppRoutes.studentHome,
          UserRole.instructor => AppRoutes.instructorHome,
          UserRole.admin => AppRoutes.adminHome,
        };
      }

      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        builder: (_, _) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginScreen(),
      ),
      GoRoute(
        path: AppRoutes.deactivated,
        builder: (_, _) => const _DeactivatedScreen(),
      ),
      GoRoute(
        path: AppRoutes.dbError,
        builder: (_, _) => const _DbErrorScreen(),
      ),
      GoRoute(
        path: AppRoutes.signup,
        builder: (context, state) => SignupScreen(
          initialEmail: state.extra as String?,
        ),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (_, _) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: AppRoutes.changePassword,
        builder: (_, _) => const ChangePasswordScreen(),
      ),
      // Student shell
      ShellRoute(
        builder: (_, _, child) => StudentShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.studentHome,
            builder: (_, _) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.studentAppointmentDetail,
            builder: (_, state) => _AppointmentDeepLinkScreen(
              appointmentId: state.pathParameters['id']!,
              viewerRole: AppointmentViewerRole.student,
            ),
          ),
        ],
      ),
      // Instructor shell
      ShellRoute(
        builder: (_, _, child) => InstructorShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.instructorHome,
            builder: (_, _) => const SizedBox.shrink(),
          ),
          GoRoute(
            path: AppRoutes.instructorAppointmentDetail,
            builder: (_, state) => _AppointmentDeepLinkScreen(
              appointmentId: state.pathParameters['id']!,
              viewerRole: AppointmentViewerRole.instructor,
            ),
          ),
        ],
      ),
      // Admin shell
      ShellRoute(
        builder: (_, _, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.adminHome,
            builder: (_, _) => const SizedBox.shrink(),
          ),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(
        child: Text('Page not found: ${state.error}'),
      ),
    ),
  );

  ref.onDispose(router.dispose);

  return router;
});

// ─── deactivated screen ──────────────────────────────────────────────────────

class _DeactivatedScreen extends ConsumerWidget {
  const _DeactivatedScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTr = Localizations.localeOf(context).languageCode == 'tr';

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.block, size: 72, color: Colors.red),
              const SizedBox(height: 24),
              Text(
                isTr ? 'Hesabınız Devre Dışı' : 'Account Deactivated',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                isTr
                    ? 'Hesabınız bir yönetici tarafından devre dışı bırakılmıştır. Daha fazla bilgi için yöneticinizle iletişime geçin.'
                    : 'Your account has been deactivated by an administrator. Please contact your administrator for more information.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    await FcmService.dispose();
                    await ref.read(authRepositoryProvider).signOut();
                  },
                  child: Text(isTr ? 'Çıkış Yap' : 'Sign Out'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── db error screen ─────────────────────────────────────────────────────────

class _DbErrorScreen extends ConsumerWidget {
  const _DbErrorScreen();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.cloud_off, size: 72, color: Colors.orange),
              const SizedBox(height: 24),
              Text(
                'Firestore Erişilemiyor',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                'Firestore veritabanına erişilemiyor.\n\n'
                "→ Firebase Console'dan Firestore Database'i oluşturun.\n"
                '→ Ardından kuralları deploy edin:\n'
                '   firebase deploy --only firestore:rules,firestore:indexes',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () async {
                    await FcmService.dispose();
                    await ref.read(authRepositoryProvider).signOut();
                  },
                  child: const Text('Çıkış Yap'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── deep-link detail screen ─────────────────────────────────────────────────

class _AppointmentDeepLinkScreen extends ConsumerWidget {
  const _AppointmentDeepLinkScreen({
    required this.appointmentId,
    required this.viewerRole,
  });

  final String appointmentId;
  final AppointmentViewerRole viewerRole;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appointmentAsync =
        ref.watch(_appointmentByIdProvider(appointmentId));
    return appointmentAsync.when(
      data: (appointment) {
        if (appointment == null) {
          return const Scaffold(
            body: Center(child: Text('Appointment not found')),
          );
        }
        return AppointmentDetailScreen(
          appointment: appointment,
          viewerRole: viewerRole,
        );
      },
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) =>
          Scaffold(body: Center(child: Text('Error: $e'))),
    );
  }
}
