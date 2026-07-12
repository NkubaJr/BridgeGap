import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../models/app_user.dart';
import '../../providers/auth_provider.dart';
import '../../providers/startup_provider.dart';
import '../auth/login_screen.dart';
import '../startup/startup_setup_screen.dart';
import 'student_nav_shell.dart';
import 'startup_nav_shell.dart';

class RootShell extends ConsumerWidget {
  const RootShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(body: Center(child: Text('Something went wrong: $err'))),
      data: (user) {
        if (user == null) return const LoginScreen();

        final appUserAsync = ref.watch(currentAppUserProvider);
        return appUserAsync.when(
          loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (err, _) => Scaffold(body: Center(child: Text('Error loading profile: $err'))),
          data: (appUser) {
            if (appUser == null) {
              return const Scaffold(body: Center(child: Text('User profile not found.')));
            }

            if (appUser.role == UserRole.student) {
              return const StudentNavShell();
            }

            final myStartupAsync = ref.watch(myStartupProvider);
            return myStartupAsync.when(
              loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
              error: (err, _) => Scaffold(body: Center(child: Text('Error: $err'))),
              data: (startup) {
                if (startup == null) {
                  return const StartupSetupScreen();
                }
                return const StartupNavShell();
              },
            );
          },
        );
      },
    );
  }
}
