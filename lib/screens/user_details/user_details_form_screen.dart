import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../bloc/auth/auth_bloc.dart';
import '../../bloc/user/user_bloc.dart';
import '../../models/user_profile.dart';
import '../../core/utils/bmi_calculator.dart';

class UserDetailsFormScreen extends StatefulWidget {
  const UserDetailsFormScreen({super.key});

  @override
  State<UserDetailsFormScreen> createState() => _UserDetailsFormScreenState();
}

class _UserDetailsFormScreenState extends State<UserDetailsFormScreen> {
  int _step = 0;
  final _nameController = TextEditingController();
  DateTime? _dateOfBirth;
  bool _heightUnitCm = true; // true = cm, false = ft
  bool _weightUnitKg = true;
  double _heightCm = 170;
  int _heightFeet = 5, _heightInches = 9;
  double _weightKg = 70;
  double _weightLbs = 154;
  String _gender = 'Other';
  double get _progress => (_step + 1) / 5;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step < 4) {
      setState(() => _step++);
    } else {
      _submit();
    }
  }

  void _prevStep() {
    if (_step > 0) setState(() => _step--);
  }

  void _submit() {
    final authState = context.read<AuthBloc>().state;
    if (authState is! AuthAuthenticated) return;

    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter your name')),
      );
      return;
    }

    double weightKg = _weightUnitKg ? _weightKg : BMICalculator.lbsToKg(_weightLbs);
    double heightM = _heightUnitCm
        ? BMICalculator.cmToM(_heightCm)
        : BMICalculator.ftInchesToM(_heightFeet, _heightInches);

    final profile = UserProfile(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      authUserId: authState.user.uid,
      name: name,
      weightKg: weightKg,
      heightM: heightM,
      gender: _gender,
      dateOfBirth: _dateOfBirth,
      useMetricUnits: _heightUnitCm && _weightUnitKg,
      weightHistory: [
        WeightEntry(date: DateTime.now(), weightKg: weightKg),
      ],
    );

    context.read<UserBloc>().add(UserAddProfile(
          authUserId: authState.user.uid,
          profile: profile,
        ));
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Body Data'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _step > 0 ? _prevStep : () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Body Data', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                LinearProgressIndicator(value: _progress),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: _buildStepContent(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _validateStep() ? _nextStep : null,
                child: Text(_step == 4 ? 'Save' : 'Continue'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _validateStep() {
    switch (_step) {
      case 0:
        return _nameController.text.trim().isNotEmpty;
      case 1:
        return _dateOfBirth != null;
      case 2:
        return true;
      case 3:
        return true;
      case 4:
        return true;
      default:
        return false;
    }
  }

  Widget _buildStepContent() {
    switch (_step) {
      case 0:
        return _buildNameStep();
      case 1:
        return _buildAgeStep();
      case 2:
        return _buildHeightStep();
      case 3:
        return _buildWeightStep();
      case 4:
        return _buildGenderStep();
      default:
        return const SizedBox();
    }
  }

  Widget _buildNameStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your name', style: GoogleFonts.poppins(fontSize: 18)),
        const SizedBox(height: 16),
        TextFormField(
          controller: _nameController,
          decoration: const InputDecoration(hintText: 'Enter your name'),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildAgeStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your age', style: GoogleFonts.poppins(fontSize: 18)),
        const SizedBox(height: 16),
        ListTile(
          title: Text(
            _dateOfBirth != null
                ? '${_dateOfBirth!.day}/${_dateOfBirth!.month}/${_dateOfBirth!.year}'
                : 'Select date',
          ),
          trailing: const Icon(Icons.edit),
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _dateOfBirth ?? DateTime(2000),
              firstDate: DateTime(1900),
              lastDate: DateTime.now(),
            );
            if (date != null) setState(() => _dateOfBirth = date);
          },
        ),
      ],
    );
  }

  Widget _buildHeightStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your height', style: GoogleFonts.poppins(fontSize: 18)),
        const SizedBox(height: 16),
        Row(
          children: [
            _unitToggle('CM', _heightUnitCm, () => setState(() => _heightUnitCm = true)),
            const SizedBox(width: 12),
            _unitToggle('FT', !_heightUnitCm, () => setState(() => _heightUnitCm = false)),
          ],
        ),
        const SizedBox(height: 24),
        if (_heightUnitCm)
          Column(
            children: [
              Text('${_heightCm.round()} cm',
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
              Slider(
                value: _heightCm,
                min: 50,
                max: 250,
                divisions: 200,
                onChanged: (v) => setState(() => _heightCm = v),
              ),
            ],
          )
        else
          Column(
            children: [
              Text("$_heightFeet'$_heightInches\"",
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  DropdownButton<int>(
                    value: _heightFeet,
                    items: List.generate(8, (i) => i + 4)
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v ft')))
                        .toList(),
                    onChanged: (v) => setState(() => _heightFeet = v ?? 5),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<int>(
                    value: _heightInches,
                    items: List.generate(12, (i) => i)
                        .map((v) => DropdownMenuItem(value: v, child: Text('$v in')))
                        .toList(),
                    onChanged: (v) => setState(() => _heightInches = v ?? 9),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildWeightStep() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your weight', style: GoogleFonts.poppins(fontSize: 18)),
        const SizedBox(height: 16),
        Row(
          children: [
            _unitToggle('KGS', _weightUnitKg, () => setState(() => _weightUnitKg = true)),
            const SizedBox(width: 12),
            _unitToggle('LBS', !_weightUnitKg, () => setState(() => _weightUnitKg = false)),
          ],
        ),
        const SizedBox(height: 24),
        if (_weightUnitKg)
          Column(
            children: [
              Text('${_weightKg.toStringAsFixed(1)} kg',
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
              Slider(
                value: _weightKg,
                min: 20,
                max: 200,
                divisions: 180,
                onChanged: (v) => setState(() => _weightKg = v),
              ),
            ],
          )
        else
          Column(
            children: [
              Text('${_weightLbs.toStringAsFixed(1)} lbs',
                  style: GoogleFonts.poppins(fontSize: 24, fontWeight: FontWeight.bold)),
              Slider(
                value: _weightLbs,
                min: 44,
                max: 440,
                divisions: 396,
                onChanged: (v) => setState(() => _weightLbs = v),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildGenderStep() {
    const genders = ['Male', 'Female', 'Other'];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Your gender', style: GoogleFonts.poppins(fontSize: 18)),
        const SizedBox(height: 16),
        ...genders.map((g) => RadioListTile<String>(
              title: Text(g),
              value: g,
              groupValue: _gender,
              onChanged: (v) => setState(() => _gender = v ?? 'Other'),
            )),
      ],
    );
  }

  Widget _unitToggle(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? Colors.black87 : Colors.grey.shade200,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
