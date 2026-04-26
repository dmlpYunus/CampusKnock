import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/router/app_router.dart';
import '../../../core/utils/validators.dart';
import '../../shared/providers/auth_providers.dart';
import '../login/login_notifier.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _passFocus = FocusNode();
  bool _obscure = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passController.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(loginNotifierProvider);
    final locale = ref.watch(guestLocaleProvider);
    final isTr = locale.languageCode == 'tr';
    final guestTheme = ref.watch(guestThemeModeProvider);
    final isDark = guestTheme == ThemeMode.dark ||
        (guestTheme == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(loginNotifierProvider, (_, next) {
      next.whenOrNull(
        error: (e, _) => _showErrorDialog(e.toString(), isTr),
      );
    });

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          actions: [
            IconButton(
              onPressed: () =>
                  ref.read(guestThemeModeProvider.notifier).state =
                      isDark ? ThemeMode.light : ThemeMode.dark,
              icon: Icon(
                isDark ? Icons.wb_sunny_outlined : Icons.dark_mode_outlined,
              ),
            ),
            TextButton(
              onPressed: () =>
                  ref.read(guestLocaleProvider.notifier).state =
                      isTr ? const Locale('en') : const Locale('tr'),
              child: Text(
                isTr ? 'EN' : 'TR',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const SizedBox(height: 40),
                  const Text(
                    'CampusKnock',
                    style:
                        TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 40),
                  Image.asset('assets/images/password.png', scale: 4),
                  const SizedBox(height: 40),
                  TextFormField(
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) =>
                        FocusScope.of(context).requestFocus(_passFocus),
                    validator: AppValidators.emailValidator(locale.languageCode),
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.only(left: 18),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blueAccent),
                      ),
                      labelText: l10n.email,
                      hintText: 'xxxx@university.edu.tr',
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    focusNode: _passFocus,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _passController,
                    keyboardType: TextInputType.visiblePassword,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: (v) => v == null || v.isEmpty
                        ? AppValidators.requiredMessage(locale.languageCode)
                        : null,
                    decoration: InputDecoration(
                      contentPadding: const EdgeInsets.only(left: 18),
                      focusedBorder: const OutlineInputBorder(
                        borderSide: BorderSide(color: Colors.blue),
                      ),
                      labelText: l10n.password,
                      hintText: '*******',
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure ? Icons.visibility_off : Icons.visibility,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                    obscureText: _obscure,
                  ),
                  Container(
                    margin: const EdgeInsets.only(top: 20),
                    child: state.isLoading
                        ? const CircularProgressIndicator()
                        : OutlinedButton(
                            onPressed: _submit,
                            child: Text(l10n.login),
                          ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextButton(
                        onPressed: () =>
                            context.push(AppRoutes.forgotPassword),
                        child: Text(l10n.forgotPassword),
                      ),
                      TextButton(
                        onPressed: () => context.push(
                          AppRoutes.signup,
                          extra: _emailController.text.trim(),
                        ),
                        child: Text(
                          isTr
                              ? 'Hesabınız yok mu?'
                              : "Don't have an account?",
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      unawaited(ref.read(loginNotifierProvider.notifier).signIn(
            email: _emailController.text.trim(),
            password: _passController.text,
          ));
    }
  }

  void _showErrorDialog(String raw, bool isTr) {
    unawaited(showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isTr ? 'Giriş Başarısız' : 'Login Failed'),
        content: Text(_friendlyError(raw, isTr)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isTr ? 'Tamam' : 'OK'),
          ),
        ],
      ),
    ));
  }

  String _friendlyError(String raw, bool isTr) {
    if (raw.contains('operation-not-allowed')) {
      return isTr
          ? "Firebase Authentication'da Email/Password yöntemi etkinleştirilmemiş. "
              'Firebase Console → Authentication → Sign-in method kontrol edin.'
          : 'Email/Password sign-in is not enabled. '
              'Check Firebase Console → Authentication → Sign-in method.';
    }
    if (raw.contains('invalid-credential') ||
        raw.contains('invalid-credentials') ||
        raw.contains('wrong-password') ||
        raw.contains('user-not-found')) {
      return isTr
          ? 'Email veya şifre hatalı.'
          : 'Incorrect email or password.';
    }
    if (raw.contains('user-disabled') ||
        raw.contains('Account is deactivated')) {
      return isTr
          ? 'Hesabınız devre dışı bırakılmış. Yönetici ile iletişime geçin.'
          : 'Your account has been deactivated. Contact the administrator.';
    }
    if (raw.contains('too-many-requests')) {
      return isTr
          ? 'Çok fazla hatalı deneme. Lütfen bir süre bekleyin.'
          : 'Too many failed attempts. Please wait a moment.';
    }
    if (raw.contains('network-request-failed')) {
      return isTr
          ? 'İnternet bağlantısını kontrol edin.'
          : 'Check your internet connection.';
    }
    return isTr
        ? 'Giriş başarısız. Lütfen tekrar deneyin.'
        : 'Login failed. Please try again.';
  }
}
