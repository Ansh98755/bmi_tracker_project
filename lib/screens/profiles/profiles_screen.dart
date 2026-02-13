import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/user/user_bloc.dart';
import '../../models/user_profile.dart';
import '../../core/utils/bmi_calculator.dart';

class ProfilesScreen extends StatelessWidget {
  const ProfilesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profiles'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddProfileDialog(context),
          ),
        ],
      ),
      body: BlocBuilder<UserBloc, UserState>(
        builder: (context, state) {
          if (state is! UserProfilesLoaded) {
            return const Center(child: CircularProgressIndicator());
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.profiles.length,
            itemBuilder: (context, i) {
              final profile = state.profiles[i];
              final isCurrent = profile.id == state.currentProfile.id;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: isCurrent ? Theme.of(context).primaryColor.withValues(alpha: 0.1) : null,
                child: ListTile(
                  leading: CircleAvatar(
                    child: Text(profile.name[0].toUpperCase()),
                  ),
                  title: Text(
                    profile.name,
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    'BMI: ${profile.bmi.toStringAsFixed(1)} (${BMICalculator.getCategory(profile.bmi)})',
                    style: GoogleFonts.poppins(fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!isCurrent)
                        IconButton(
                          icon: const Icon(Icons.swap_horiz),
                          onPressed: () {
                            final authState = context.read<AuthBloc>().state;
                            if (authState is AuthAuthenticated) {
                              context.read<UserBloc>().add(UserSwitchProfile(
                                    authUserId: authState.user.uid,
                                    profileId: profile.id,
                                  ));
                              context.pop();
                            }
                          },
                        ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () => _confirmDelete(context, profile),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showAddProfileDialog(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    context.push('/user-details').then((_) {
      // User might have added a profile - UserBloc will handle via UserDetailsFormScreen
    });

    // Actually, the user-details form creates a NEW profile. We need a way to add
    // additional profiles. Let me create an "Add Profile" flow that goes to user details
    // but the form should support "adding" vs "first time". Actually the current flow
    // adds a profile. So pushing /user-details will show the form - when they submit,
    // it calls UserAddProfile. But we need to NOT replace the current profile if they
    // already have one - we're adding. Let me check UserDetailsFormScreen - it calls
    // UserAddProfile which adds to the list and sets as current. So that works for
    // "add new profile". Good.

    // But wait - if we push /user-details, the form will run. When they save, it goes
    // to /home. So we need a different route or a flag. Let me add a query param
    // ?add=true for adding additional profiles. Actually the UserDetailsFormScreen
    // is used both for first-time (no profiles) and add new. The UserAddProfile
    // handles both. So pushing /user-details should work. Let me verify the flow...

    // When user has profiles and taps "Add", we go to /user-details. The form submits
    // with UserAddProfile which adds and sets as current. Then context.go('/home').
    // So we need to go to user-details. Good.
  }

  void _confirmDelete(BuildContext context, UserProfile profile) {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Profile?'),
        content: Text(
          'Remove ${profile.name}? This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<UserBloc>().add(UserDeleteProfile(
                    authUserId: authState.user.uid,
                    profileId: profile.id,
                  ));
              Navigator.pop(ctx);
              if (context.mounted) context.pop();
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
