import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../service/app_services.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/app_theme.dart';
import '../widgets/pill_chip.dart';

/// Login and Register on one screen. After success the AuthGate switches to
/// the right screens for the role.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  int _tab = 0; // 0 = Login, 1 = Register
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final auth = Services.auth;
    final error = _tab == 0
        ? await auth.login(_phone.text, _password.text)
        : await auth.register(
            name: _name.text,
            phone: _phone.text,
            password: _password.text,
          );
    if (!mounted) return; // login worked: the gate already changed screens
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isLogin = _tab == 0;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.magenta,
                    borderRadius: BorderRadius.circular(AppTheme.cardRadius),
                  ),
                  child: const Icon(Icons.sports_esports,
                      size: 36, color: AppColors.ink),
                ),
                const SizedBox(height: 16),
                Text('CONTROLLER', style: AppText.heading(34)),
                const SizedBox(height: 6),
                Text('Book your PlayStation in seconds.',
                    style: AppText.muted(14)),
                const SizedBox(height: 28),
                SegmentedTabs(
                  labels: const ['Login', 'Register'],
                  index: _tab,
                  onChanged: (i) => setState(() {
                    _tab = i;
                    _error = null;
                  }),
                ),
                const SizedBox(height: 18),
                if (!isLogin) ...[
                  AppTextField(
                    key: const ValueKey('name-field'),
                    label: 'Name',
                    controller: _name,
                    hint: 'Your name',
                  ),
                  const SizedBox(height: 14),
                ],
                AppTextField(
                  key: const ValueKey('phone-field'),
                  label: 'Phone',
                  controller: _phone,
                  hint: '01xxxxxxxxx',
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(11),
                  ],
                ),
                const SizedBox(height: 14),
                AppTextField(
                  key: const ValueKey('password-field'),
                  label: 'Password',
                  controller: _password,
                  hint: isLogin ? null : 'At least 6 characters',
                  obscure: true,
                  onSubmitted: (_) => _submit(),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Text(_error!,
                      style: AppText.body(13, color: AppColors.magenta)),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: AppButton(
                    _busy
                        ? 'Please wait...'
                        : (isLogin ? 'Login' : 'Create account'),
                    onPressed: _busy ? null : _submit,
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: GestureDetector(
                    onTap: () => setState(() {
                      _tab = isLogin ? 1 : 0;
                      _error = null;
                    }),
                    child: Text(
                      isLogin
                          ? 'New here? Choose Register'
                          : 'Have an account? Choose Login',
                      style: AppText.muted(13),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
