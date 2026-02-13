import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/user/user_bloc.dart';
import '../../models/user_profile.dart';
import '../../core/utils/bmi_calculator.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _weightController;
  late TextEditingController _heightController;
  bool _isMetric = true;

  @override
  void initState() {
    super.initState();
    final state = context.read<UserBloc>().state;
    if (state is UserProfilesLoaded) {
      final p = state.currentProfile;
      _isMetric = p.useMetricUnits;
      _weightController = TextEditingController(
        text: p.weightKg.toStringAsFixed(1),
      );
      _heightController = TextEditingController(
        text: (p.heightM * 100).toStringAsFixed(0),
      );
    } else {
      _weightController = TextEditingController(text: '70');
      _heightController = TextEditingController(text: '170');
    }
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  void _save() {
    final authState = context.read<AuthBloc>().state;
    final userState = context.read<UserBloc>().state;
    if (authState is! AuthAuthenticated || userState is! UserProfilesLoaded) return;

    final weightKg = double.tryParse(_weightController.text);
    final heightCm = double.tryParse(_heightController.text);
    if (weightKg == null || weightKg < 20 || weightKg > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid weight (20-300 kg)')),
      );
      return;
    }
    if (heightCm == null || heightCm < 50 || heightCm > 300) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid height (50-300 cm)')),
      );
      return;
    }

    final heightM = BMICalculator.cmToM(heightCm);
    final history = List<WeightEntry>.from(userState.currentProfile.weightHistory);
    history.add(WeightEntry(date: DateTime.now(), weightKg: weightKg));
    history.sort((a, b) => a.date.compareTo(b.date));

    final updated = userState.currentProfile.copyWith(
      weightKg: weightKg,
      heightM: heightM,
      weightHistory: history,
      useMetricUnits: _isMetric,
    );

    context.read<UserBloc>().add(UserUpdateProfile(
          authUserId: authState.user.uid,
          profile: updated,
        ));

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated! BMI recalculated.')),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Update Height & Weight',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Changes will update your BMI and weight history.',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _weightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Weight (kg)',
                hintText: 'Enter weight in kg',
                suffixText: 'kg',
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _heightController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Height (cm)',
                hintText: 'Enter height in cm',
                suffixText: 'cm',
              ),
            ),
            const SizedBox(height: 24),
            SwitchListTile(
              title: const Text('Use metric units (kg/cm)'),
              value: _isMetric,
              onChanged: (v) => setState(() => _isMetric = v),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
