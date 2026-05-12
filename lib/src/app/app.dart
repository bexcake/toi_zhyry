import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../core/widgets/app_widgets.dart';
import 'di/app_scope.dart';
import 'shell/app_shell.dart';
import '../features/auth/presentation/auth_page.dart';

class ToiZhyryApp extends StatefulWidget {
  const ToiZhyryApp({super.key});

  @override
  State<ToiZhyryApp> createState() => _ToiZhyryAppState();
}

class _ToiZhyryAppState extends State<ToiZhyryApp> {
  late final AppScope _scope;

  @override
  void initState() {
    super.initState();
    _scope = AppScope.create();
    _scope.session.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scope.session,
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Toi Zhyry',
          theme: buildAppTheme(),
          home: !_scope.session.initialized
              ? const _SplashScreen()
              : !_scope.session.isAuthenticated
              ? AuthPage(session: _scope.session)
              : AppShell(scope: _scope),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AppGradientBackground(
        child: const Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BrandMark(showSubtitle: true),
              SizedBox(height: 24),
              CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
