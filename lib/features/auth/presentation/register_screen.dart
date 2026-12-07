import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/api/api_exception.dart';
import '../../../core/l10n/locale_controller.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../../../shared/widgets/async_states.dart';
import '../../../shared/widgets/brand_mark.dart';
import '../data/auth_repository.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  Timer? _resendTimer;
  bool _codeSent = false;
  bool _submitted = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _resendTimer?.cancel();
    _name.dispose();
    _phone.dispose();
    _code.dispose();
    _password.dispose();
    _confirmation.dispose();
    super.dispose();
  }

  Future<void> _sendCode() async {
    final strings = ref.read(stringsProvider);
    if (_name.text.trim().isEmpty) {
      setState(() => _error = strings.t('register.name_required'));
      return;
    }
    if (_phone.text.trim().isEmpty) {
      setState(() => _error = strings.t('activate.phone_required'));
      return;
    }
    await _run((repository, locale) async {
      await repository.requestRegistrationCode(_phone.text.trim(), locale);
      if (!mounted) return;
      _resendTimer?.cancel();
      _resendTimer = Timer(const Duration(seconds: 60), () {
        if (mounted) setState(() => _resendTimer = null);
      });
      _code.clear();
      setState(() => _codeSent = true);
    });
  }

  Future<void> _verify() async {
    final strings = ref.read(stringsProvider);
    final error = switch ((_code.text.length, _password.text.length)) {
      (!= 6, _) => 'register.code_required',
      (_, < 8) => 'activate.password_length',
      _ when _password.text != _confirmation.text =>
        'activate.password_mismatch',
      _ => null,
    };
    if (error != null) {
      setState(() => _error = strings.t(error));
      return;
    }

    await _run((repository, locale) async {
      await repository.verifyRegistration(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        code: _code.text,
        password: _password.text,
        locale: locale,
      );
      if (!mounted) return;
      _password.clear();
      _confirmation.clear();
      setState(() => _submitted = true);
    });
  }

  Future<void> _run(
    Future<void> Function(AuthRepository, String) action,
  ) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final locale = ref.read(localeControllerProvider);
    try {
      await action(
        ref.read(authRepositoryProvider),
        locale.locale.languageCode,
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error is ApiException && error.statusCode == 429
            ? locale.strings.t('register.rate_limited')
            : errorMessageFor(
                error,
                locale.strings.t('state.offline'),
                locale.strings.t('register.failed'),
              );
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: AppSpacing.md,
                children: [
                  const Center(child: BrandMark(size: 64)),
                  Text(
                    strings.t(
                      _submitted ? 'register.submitted' : 'register.title',
                    ),
                    textAlign: TextAlign.center,
                    style: AppText.display,
                  ),
                  Text(
                    _submitted
                        ? strings.t('register.pending')
                        : _codeSent
                        ? strings.t('register.code_sent', {
                            'phone': _phone.text.trim(),
                          })
                        : strings.t('register.instructions'),
                    textAlign: TextAlign.center,
                    style: AppText.bodyMuted,
                  ),
                  if (!_submitted) ...[
                    if (!_codeSent) ...[
                      AppTextField(
                        label: strings.t('register.name'),
                        controller: _name,
                        enabled: !_busy,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(120),
                        ],
                      ),
                      AppTextField(
                        label: strings.t('activate.phone'),
                        controller: _phone,
                        enabled: !_busy,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [LengthLimitingTextInputFormatter(32)],
                      ),
                    ] else ...[
                      AppTextField(
                        label: strings.t('register.code'),
                        controller: _code,
                        enabled: !_busy,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                      ),
                      AppTextField(
                        label: strings.t('activate.password'),
                        controller: _password,
                        enabled: !_busy,
                        obscureText: true,
                        inputFormatters: [LengthLimitingTextInputFormatter(72)],
                      ),
                      AppTextField(
                        label: strings.t('activate.confirm'),
                        controller: _confirmation,
                        enabled: !_busy,
                        obscureText: true,
                        inputFormatters: [LengthLimitingTextInputFormatter(72)],
                      ),
                    ],
                    if (_error case final error?)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: const TextStyle(color: AppColors.danger),
                        ),
                      ),
                    AppButton(
                      label: strings.t(
                        _codeSent ? 'register.submit' : 'register.send_code',
                      ),
                      busy: _busy,
                      onPressed: _codeSent ? _verify : _sendCode,
                    ),
                    if (_codeSent)
                      Wrap(
                        alignment: WrapAlignment.center,
                        children: [
                          TextButton(
                            onPressed: _busy || _resendTimer != null
                                ? null
                                : _sendCode,
                            child: Text(strings.t('register.resend')),
                          ),
                          TextButton(
                            onPressed: _busy
                                ? null
                                : () => setState(() {
                                    _codeSent = false;
                                    _error = null;
                                  }),
                            child: Text(strings.t('register.change_phone')),
                          ),
                        ],
                      ),
                  ],
                  TextButton(
                    onPressed: _busy ? null : () => context.go('/login'),
                    child: Text(strings.t('activate.back_to_login')),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
