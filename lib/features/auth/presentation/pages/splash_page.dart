import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/services/prefs_service.dart';
import '../bloc/auth_bloc.dart';
import '../bloc/auth_event.dart';
import '../bloc/auth_state.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _checkOnboardingAndAuth();
  }

  Future<void> _checkOnboardingAndAuth() async {
    final onboardingDone = await PrefsService.isOnboardingDone();

    if (!mounted) return;

    if (!onboardingDone) {
      // L'utilisateur n'a pas encore vu l'onboarding → onboarding
      context.go('/onboarding');
    } else {
      // L'onboarding est fait → vérifier l'authentification
      context.read<AuthBloc>().add(AuthInitialEvent());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<AuthBloc, AuthState>(
        listener: (context, state) {
          if (state is AuthAuthenticatedState) {
            context.go('/home');
          }

          if (state is AuthUnauthenticatedState) {
            context.go('/login');
          }

          if (state is AuthCheckConnectionState) {
            context.go('/noInternetPage');
          }
        },
        child: const Center(child: CircularProgressIndicator()),
      ),
    );
  }
}
