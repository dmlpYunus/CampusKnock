import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/localization/l10n/app_localizations.dart';
import '../../../core/utils/validators.dart';
import '../../../data/models/department_model.dart';
import '../../shared/providers/auth_providers.dart';
import '../../shared/providers/repository_providers.dart';
import '../signup/signup_notifier.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key, this.initialEmail});

  final String? initialEmail;

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passController = TextEditingController();
  final _confirmPassController = TextEditingController();
  final _studentNumberController = TextEditingController();

  // FocusNodes for field-to-field navigation
  final _lastNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _studentNumberFocus = FocusNode();
  final _passFocus = FocusNode();
  final _confirmPassFocus = FocusNode();

  String? _selectedDepartmentId;
  String? _selectedDepartmentName;
  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passController.dispose();
    _confirmPassController.dispose();
    _studentNumberController.dispose();
    _lastNameFocus.dispose();
    _emailFocus.dispose();
    _studentNumberFocus.dispose();
    _passFocus.dispose();
    _confirmPassFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(signupNotifierProvider);
    final departmentsAsync = ref.watch(departmentsForSignupProvider);
    final locale = ref.watch(guestLocaleProvider);
    final isTr = locale.languageCode == 'tr';
    final guestTheme = ref.watch(guestThemeModeProvider);
    final isDark = guestTheme == ThemeMode.dark ||
        (guestTheme == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    final l10n = AppLocalizations.of(context)!;

    ref.listen(signupNotifierProvider, (_, next) {
      next.whenOrNull(
        error: (e, _) => _showSnackBar(_friendlyError(e.toString(), isTr)),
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
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20),
                    const Text(
                      'CampusKnock',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: Colors.blueGrey,
                      ),
                    ),
                    const SizedBox(height: 30),
                    _buildTextField(
                      controller: _firstNameController,
                      label: l10n.firstName,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_lastNameFocus),
                      validator: (v) => AppValidators.required(
                        v,
                        label: isTr ? 'Ad' : 'First name',
                        locale: locale.languageCode,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: _lastNameController,
                      focusNode: _lastNameFocus,
                      label: l10n.lastName,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_emailFocus),
                      validator: (v) => AppValidators.required(
                        v,
                        label: isTr ? 'Soyad' : 'Last name',
                        locale: locale.languageCode,
                      ),
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: _emailController,
                      focusNode: _emailFocus,
                      label: l10n.email,
                      hint: 'xxxx@university.edu.tr',
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) => FocusScope.of(context)
                          .requestFocus(_studentNumberFocus),
                      validator: AppValidators.emailValidator(locale.languageCode),
                    ),
                    const SizedBox(height: 20),
                    _buildTextField(
                      controller: _studentNumberController,
                      focusNode: _studentNumberFocus,
                      label: l10n.studentNumber,
                      textInputAction: TextInputAction.next,
                      onSubmitted: (_) =>
                          FocusScope.of(context).requestFocus(_passFocus),
                      validator: (v) => AppValidators.studentNumberLocalized(
                          v, locale.languageCode),
                    ),
                    const SizedBox(height: 20),
                    // Searchable department field
                    departmentsAsync.when(
                      data: (departments) => departments.isEmpty
                          ? const SizedBox.shrink()
                          : _DepartmentField(
                              isTr: isTr,
                              l10n: l10n,
                              departments: departments,
                              selectedId: _selectedDepartmentId,
                              selectedName: _selectedDepartmentName,
                              onSelected: (id, name) => setState(() {
                                _selectedDepartmentId = id;
                                _selectedDepartmentName = name;
                              }),
                            ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, s) => InputDecorator(
                        decoration: InputDecoration(
                          labelText: l10n.department,
                          border: const OutlineInputBorder(
                            borderRadius:
                                BorderRadius.all(Radius.circular(20)),
                          ),
                          errorText: isTr
                              ? 'Bölümler yüklenemedi'
                              : 'Could not load departments',
                        ),
                        child: const SizedBox(height: 20),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Password
                    TextFormField(
                      focusNode: _passFocus,
                      controller: _passController,
                      obscureText: _obscurePass,
                      textInputAction: TextInputAction.next,
                      onFieldSubmitted: (_) => FocusScope.of(context)
                          .requestFocus(_confirmPassFocus),
                      validator: (v) => AppValidators.passwordLocalized(
                          v, locale.languageCode),
                      decoration: InputDecoration(
                        labelText: l10n.password,
                        hintText: '******',
                        border: const OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(20)),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscurePass
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () =>
                              setState(() => _obscurePass = !_obscurePass),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    // Confirm password
                    TextFormField(
                      focusNode: _confirmPassFocus,
                      controller: _confirmPassController,
                      obscureText: _obscureConfirm,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _submit(),
                      validator: (v) => AppValidators.confirmPassword(
                          v, _passController.text,
                          locale: locale.languageCode),
                      decoration: InputDecoration(
                        labelText: l10n.confirmPassword,
                        hintText: '******',
                        border: const OutlineInputBorder(
                          borderRadius:
                              BorderRadius.all(Radius.circular(20)),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _obscureConfirm
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                          onPressed: () => setState(
                              () => _obscureConfirm = !_obscureConfirm),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (state.isLoading)
                      const CircularProgressIndicator()
                    else
                      OutlinedButton(
                        onPressed: _submit,
                        child: Text(l10n.register),
                      ),
                    const SizedBox(height: 20),
                    TextButton(
                      onPressed: () => context.pop(),
                      child: Text(
                        isTr
                            ? 'Zaten hesabınız var mı?'
                            : 'Already have an account?',
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    FocusNode? focusNode,
    String? hint,
    bool obscure = false,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction textInputAction = TextInputAction.next,
    void Function(String)? onSubmitted,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      obscureText: obscure,
      textInputAction: textInputAction,
      onFieldSubmitted: onSubmitted,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      final l10n = AppLocalizations.of(context)!;
      final isTr = ref.read(guestLocaleProvider).languageCode == 'tr';
      final departments =
          ref.read(departmentsForSignupProvider).asData?.value ?? [];
      if (departments.isNotEmpty && _selectedDepartmentId == null) {
        _showSnackBar(
          isTr ? 'Lütfen bölüm seçin' : 'Please select a department',
        );
        return;
      }

      final studentNumber = _studentNumberController.text.trim();
      final isTaken = await ref
          .read(studentRepositoryProvider)
          .isStudentNumberTaken(studentNumber);
      if (isTaken) {
        _showSnackBar(l10n.studentNumberExists);
        return;
      }

      await ref.read(signupNotifierProvider.notifier).signUp(
            firstName: _firstNameController.text.trim(),
            lastName: _lastNameController.text.trim(),
            email: _emailController.text.trim(),
            password: _passController.text,
            studentNumber: studentNumber,
            departmentId: _selectedDepartmentId,
          );
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(fontSize: 14),
          textAlign: TextAlign.center,
        ),
        dismissDirection: DismissDirection.down,
        margin: const EdgeInsets.all(10),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.blueAccent,
        duration: const Duration(seconds: 6),
      ),
    );
  }

  String _friendlyError(String raw, bool isTr) {
    if (raw.contains('operation-not-allowed')) {
      return isTr
          ? "Firebase Authentication'da Email/Password yöntemi etkinleştirilmemiş. "
              'Firebase Console → Authentication → Sign-in method kontrol edin.'
          : 'Email/Password sign-in is not enabled. '
              'Check Firebase Console → Authentication → Sign-in method.';
    }
    if (raw.contains('email-already-in-use')) {
      return isTr
          ? 'Bu email adresi zaten kullanımda.'
          : 'This email address is already in use.';
    }
    if (raw.contains('invalid-email')) {
      return isTr ? 'Geçersiz email adresi.' : 'Invalid email address.';
    }
    if (raw.contains('weak-password')) {
      return isTr
          ? 'Şifre çok zayıf. Daha güçlü bir şifre seçin.'
          : 'Password is too weak. Choose a stronger password.';
    }
    if (raw.contains('network-request-failed')) {
      return isTr
          ? 'İnternet bağlantısını kontrol edin.'
          : 'Check your internet connection.';
    }
    return isTr
        ? 'Kayıt başarısız. Lütfen tekrar deneyin.'
        : 'Registration failed. Please try again.';
  }
}

// ─── Searchable Department Field ─────────────────────────────────────────────

class _DepartmentField extends StatelessWidget {
  const _DepartmentField({
    required this.isTr,
    required this.l10n,
    required this.departments,
    required this.selectedId,
    required this.selectedName,
    required this.onSelected,
  });

  final bool isTr;
  final AppLocalizations l10n;
  final List<DepartmentModel> departments;
  final String? selectedId;
  final String? selectedName;
  final void Function(String id, String name) onSelected;

  @override
  Widget build(BuildContext context) {
    final langCode = isTr ? 'tr' : 'en';
    final hintText =
        isTr ? 'Bölüm seçin' : 'Select department';

    return FormField<String>(
      key: ValueKey(selectedId),
      initialValue: selectedId,
      validator: (v) => v == null
          ? (isTr ? 'Bölüm seçin' : 'Please select a department')
          : null,
      builder: (field) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () => _openPicker(context, langCode),
              borderRadius: const BorderRadius.all(Radius.circular(20)),
              child: InputDecorator(
                decoration: InputDecoration(
                  labelText: l10n.department,
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(20)),
                  ),
                  errorText: field.errorText,
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                child: Text(
                  selectedName ?? hintText,
                  style: TextStyle(
                    color: selectedName == null
                        ? Theme.of(context).hintColor
                        : null,
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openPicker(BuildContext context, String langCode) {
    unawaited(showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => _DepartmentPicker(
        isTr: isTr,
        departments: departments,
        selectedId: selectedId,
        langCode: langCode,
        onSelected: (id, name) {
          onSelected(id, name);
          Navigator.pop(context);
        },
      ),
    ));
  }
}

class _DepartmentPicker extends StatefulWidget {
  const _DepartmentPicker({
    required this.isTr,
    required this.departments,
    required this.selectedId,
    required this.langCode,
    required this.onSelected,
  });

  final bool isTr;
  final List<DepartmentModel> departments;
  final String? selectedId;
  final String langCode;
  final void Function(String id, String name) onSelected;

  @override
  State<_DepartmentPicker> createState() => _DepartmentPickerState();
}

class _DepartmentPickerState extends State<_DepartmentPicker> {
  String _query = '';
  final _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _query.isEmpty
        ? widget.departments
        : widget.departments.where((d) {
            final name = d.name.localized(widget.langCode).toLowerCase();
            return name.contains(_query.toLowerCase());
          }).toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (_, scrollCtrl) => Column(
        children: [
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () => FocusScope.of(context).unfocus(),
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 4),
              child: Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[400],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              decoration: InputDecoration(
                hintText: widget.isTr ? 'Bölüm ara...' : 'Search department...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12, vertical: 10),
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
          ),
          Expanded(
            child: filtered.isEmpty
                ? Center(
                    child: Text(
                      widget.isTr ? 'Sonuç bulunamadı' : 'No results found',
                    ),
                  )
                : ListView.builder(
                    controller: scrollCtrl,
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final dept = filtered[i];
                      final name = dept.name.localized(widget.langCode);
                      return ListTile(
                        title: Text(name),
                        trailing: widget.selectedId == dept.id
                            ? const Icon(Icons.check, color: Colors.green)
                            : null,
                        onTap: () {
                          FocusScope.of(context).unfocus();
                          widget.onSelected(dept.id, name);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
