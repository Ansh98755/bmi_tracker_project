import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/user/user_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _hasTriggeredProfileLoad = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authState = context.read<AuthBloc>().state;
    if (!_hasTriggeredProfileLoad && authState is AuthAuthenticated) {
      _hasTriggeredProfileLoad = true;
      context.read<UserBloc>().add(UserLoadProfiles(authUserId: authState.user.uid));
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, authState) {
        if (authState is AuthAuthenticated) {
          context.read<UserBloc>().add(UserLoadProfiles(authUserId: authState.user.uid));
        } else if (authState is AuthInitial || authState is AuthError) {
          context.go('/login');
        }
      },
      child: BlocListener<UserBloc, UserState>(
        listener: (context, userState) {
          final authState = context.read<AuthBloc>().state;
          if (authState is! AuthAuthenticated) return;

          if (userState is UserNoProfiles) {
            context.go('/user-details');
          } else if (userState is UserProfilesLoaded) {
            context.go('/home');
          }
        },
        child: Scaffold(
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.monitor_weight, size: 80, color: Theme.of(context).primaryColor),
                const SizedBox(height: 16),
                Text(
                  'BMI Tracker',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 48),
                const CircularProgressIndicator(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
