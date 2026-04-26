import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/utils/validators.dart';
import '../../shared/providers/auth_providers.dart';
import 'forgot_password_notifier.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends ConsumerState<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _emailSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;
    final width = MediaQuery.of(context).size.width;
    final state = ref.watch(forgotPasswordNotifierProvider);
    final locale = ref.watch(guestLocaleProvider);
    final isTr = locale.languageCode == 'tr';
    final guestTheme = ref.watch(guestThemeModeProvider);
    final isDark = guestTheme == ThemeMode.dark ||
        (guestTheme == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final l10n = AppLocalizations.of(context)!;

    final actions = <Widget>[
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
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    ];

    if (_emailSent) {
      return _buildEmailSentScreen(context, isTr, l10n, actions);
    }

    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        centerTitle: true,
        titleSpacing: 10,
        title: Text(
          isTr ? 'Şifremi Unuttum' : 'Forgot Password',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22),
        ),
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
        ),
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        actions: actions,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: width * 0.07),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(height: height * 0.06),
              Image.asset('assets/images/pass_forget.png', scale: 3),
              const SizedBox(height: 24),
              Text(
                l10n.resetPasswordHint,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  validator: AppValidators.emailValidator(locale.languageCode),
                  decoration: InputDecoration(
                    labelText: l10n.email,
                    hintText: 'xxxx@university.edu.tr',
                    prefixIcon: const Icon(Icons.mail),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(30)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (state.isLoading)
                const CircularProgressIndicator()
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: _submit,
                    child: Text(l10n.sendResetEmail),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmailSentScreen(
    BuildContext context,
    bool isTr,
    AppLocalizations l10n,
    List<Widget> actions,
  ) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        shadowColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_outlined),
        ),
        actions: actions,
      ),
      body: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.mark_email_read, size: 80, color: Colors.green),
            const SizedBox(height: 24),
            Text(
              l10n.emailSent,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Text(
              l10n.emailSentMessage,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 32),
            OutlinedButton(
              onPressed: _resend,
              child: Text(l10n.resendEmail),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.pop(),
              child: Text(l10n.backToLogin),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_formKey.currentState!.validate()) {
      final success = await ref
          .read(forgotPasswordNotifierProvider.notifier)
          .sendReset(_emailController.text.trim());
      if (success && mounted) {
        setState(() => _emailSent = true);
      }
    }
  }

  Future<void> _resend() async {
    final isTr = ref.read(guestLocaleProvider).languageCode == 'tr';
    await ref
        .read(forgotPasswordNotifierProvider.notifier)
        .sendReset(_emailController.text.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(isTr ? 'E-posta tekrar gönderildi' : 'Email resent'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
