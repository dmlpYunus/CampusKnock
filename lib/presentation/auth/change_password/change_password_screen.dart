import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/utils/validators.dart';
import 'change_password_notifier.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState
    extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPassController = TextEditingController();
  final _newPassController = TextEditingController();
  final _newPassFocus = FocusNode();

  @override
  void dispose() {
    _currentPassController.dispose();
    _newPassController.dispose();
    _newPassFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(changePasswordNotifierProvider);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).languageCode;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          centerTitle: true,
          title: Text(l10n.changePassword),
          leading: IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back_ios_new),
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  Image.asset(
                    'assets/images/lock.png',
                    height: 160,
                  ),
                  const SizedBox(height: 32),
                  TextFormField(
                    controller: _currentPassController,
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    textInputAction: TextInputAction.next,
                    onFieldSubmitted: (_) =>
                        FocusScope.of(context).requestFocus(_newPassFocus),
                    validator: (v) => v == null || v.isEmpty
                        ? AppValidators.requiredMessage(locale)
                        : null,
                    decoration: InputDecoration(
                      labelText: l10n.currentPassword,
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    focusNode: _newPassFocus,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    controller: _newPassController,
                    keyboardType: TextInputType.visiblePassword,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    validator: (v) =>
                        AppValidators.passwordLocalized(v, locale),
                    decoration: InputDecoration(
                      labelText: l10n.newPassword,
                      border: const OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(20)),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(top: 24),
                    child: Divider(),
                  ),
                  const SizedBox(height: 16),
                  if (state.isLoading)
                    const CircularProgressIndicator()
                  else
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        shadowColor: Colors.transparent,
                        backgroundColor: Colors.transparent,
                      ),
                      onPressed: _submit,
                      child: Text(l10n.save),
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      final success = await ref
          .read(changePasswordNotifierProvider.notifier)
          .changePassword(
            currentPassword: _currentPassController.text,
            newPassword: _newPassController.text,
          );
      if (!mounted) return;
      final isTr = Localizations.localeOf(context).languageCode == 'tr';
      if (success) {
        unawaited(showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              isTr ? 'Şifre Değiştirildi' : 'Password Changed',
              style: const TextStyle(color: Colors.green),
            ),
            content: Text(
              isTr
                  ? 'Şifreniz güncellendi.'
                  : 'Your password has been updated.',
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  context.pop();
                },
                child: const Text('OK'),
              ),
            ],
          ),
        ));
      } else {
        final error = ref.read(changePasswordNotifierProvider).error;
        unawaited(showDialog<void>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(
              isTr ? 'Şifre Değiştirilemedi' : 'Password Change Failed',
              style: const TextStyle(color: Colors.redAccent),
            ),
            content: Text(
              error?.toString() ??
                  (isTr ? 'Bilinmeyen hata' : 'Unknown error'),
            ),
            actions: [
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK'),
              ),
            ],
          ),
        ));
      }
    }
  }
}
