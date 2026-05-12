import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/error/app_exception.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.session});

  final SessionController session;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  bool _isLogin = true;
  bool _submitting = false;

  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  final _registerFirstNameController = TextEditingController();
  final _registerLastNameController = TextEditingController();
  final _registerCityController = TextEditingController();
  final _registerPhoneController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();

  @override
  void dispose() {
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerFirstNameController.dispose();
    _registerLastNameController.dispose();
    _registerCityController.dispose();
    _registerPhoneController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    try {
      if (_isLogin) {
        await widget.session.login(
          email: _loginEmailController.text,
          password: _loginPasswordController.text,
        );
      } else {
        final message = await widget.session.register(
          firstName: _registerFirstNameController.text,
          lastName: _registerLastNameController.text,
          city: _registerCityController.text,
          phone: _registerPhoneController.text,
          email: _registerEmailController.text,
          password: _registerPasswordController.text,
        );
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        setState(() => _isLogin = true);
        _loginEmailController.text = _registerEmailController.text.trim();
      }
    } on AppException catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(error.message)));
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppGradientBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const BrandMark(showSubtitle: true),
                    const SizedBox(height: 28),
                    Container(
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppPalette.navy, AppPalette.teal],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(32),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isLogin ? 'Войдите в сервис' : 'Создайте аккаунт',
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Управляйте бронированиями, находите партнеров и оформляйте услуги в одном мобильном приложении Toi Zhyry.',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: Colors.white.withValues(alpha: 0.9),
                                  height: 1.5,
                                ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        setState(() => _isLogin = true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: _isLogin
                                          ? AppPalette.teal
                                          : AppPalette.teal.withValues(
                                              alpha: 0.08,
                                            ),
                                      foregroundColor: _isLogin
                                          ? Colors.white
                                          : AppPalette.ink,
                                    ),
                                    child: const Text('Вход'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () =>
                                        setState(() => _isLogin = false),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: !_isLogin
                                          ? AppPalette.teal
                                          : AppPalette.teal.withValues(
                                              alpha: 0.08,
                                            ),
                                      foregroundColor: !_isLogin
                                          ? Colors.white
                                          : AppPalette.ink,
                                    ),
                                    child: const Text('Регистрация'),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            if (_isLogin) ...[
                              TextField(
                                controller: _loginEmailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _loginPasswordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Пароль',
                                ),
                              ),
                            ] else ...[
                              TextField(
                                controller: _registerFirstNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Имя',
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _registerLastNameController,
                                decoration: const InputDecoration(
                                  labelText: 'Фамилия',
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _registerCityController,
                                decoration: const InputDecoration(
                                  labelText: 'Город',
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _registerPhoneController,
                                keyboardType: TextInputType.phone,
                                decoration: const InputDecoration(
                                  labelText: 'Телефон',
                                  hintText: '+7 777 123 45 67',
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _registerEmailController,
                                keyboardType: TextInputType.emailAddress,
                                decoration: const InputDecoration(
                                  labelText: 'Email',
                                ),
                              ),
                              const SizedBox(height: 14),
                              TextField(
                                controller: _registerPasswordController,
                                obscureText: true,
                                decoration: const InputDecoration(
                                  labelText: 'Пароль',
                                  hintText: 'Минимум 8 символов',
                                ),
                              ),
                            ],
                            const SizedBox(height: 22),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _submitting ? null : _submit,
                                child: Text(
                                  _submitting
                                      ? 'Подождите...'
                                      : _isLogin
                                      ? 'Войти'
                                      : 'Зарегистрироваться',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
