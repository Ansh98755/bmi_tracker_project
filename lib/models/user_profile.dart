class UserProfile {
  final String id;
  final String authUserId;
  String name;
  double weightKg;
  double heightM;
  String gender;
  DateTime? dateOfBirth;
  List<WeightEntry> weightHistory;
  bool useMetricUnits;

  UserProfile({
    required this.id,
    required this.authUserId,
    required this.name,
    required this.weightKg,
    required this.heightM,
    this.gender = 'Other',
    this.dateOfBirth,
    List<WeightEntry>? weightHistory,
    this.useMetricUnits = true,
  }) : weightHistory = weightHistory ?? [];

  double get bmi => weightKg / (heightM * heightM);

  UserProfile copyWith({
    String? name,
    double? weightKg,
    double? heightM,
    String? gender,
    DateTime? dateOfBirth,
    List<WeightEntry>? weightHistory,
    bool? useMetricUnits,
  }) {
    return UserProfile(
      id: id,
      authUserId: authUserId,
      name: name ?? this.name,
      weightKg: weightKg ?? this.weightKg,
      heightM: heightM ?? this.heightM,
      gender: gender ?? this.gender,
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      weightHistory: weightHistory ?? List.from(this.weightHistory),
      useMetricUnits: useMetricUnits ?? this.useMetricUnits,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'authUserId': authUserId,
        'name': name,
        'weightKg': weightKg,
        'heightM': heightM,
        'gender': gender,
        'dateOfBirth': dateOfBirth?.toIso8601String(),
        'weightHistory': weightHistory.map((e) => e.toJson()).toList(),
        'useMetricUnits': useMetricUnits,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    final history = (json['weightHistory'] as List<dynamic>?)
            ?.map((e) => WeightEntry.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return UserProfile(
      id: json['id'] as String,
      authUserId: json['authUserId'] as String,
      name: json['name'] as String,
      weightKg: (json['weightKg'] as num).toDouble(),
      heightM: (json['heightM'] as num).toDouble(),
      gender: json['gender'] as String? ?? 'Other',
      dateOfBirth: json['dateOfBirth'] != null
          ? DateTime.parse(json['dateOfBirth'] as String)
          : null,
      weightHistory: history,
      useMetricUnits: json['useMetricUnits'] as bool? ?? true,
    );
  }
}

class WeightEntry {
  final DateTime date;
  final double weightKg;

  WeightEntry({required this.date, required this.weightKg});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weightKg': weightKg,
      };

  factory WeightEntry.fromJson(Map<String, dynamic> json) => WeightEntry(
        date: DateTime.parse(json['date'] as String),
        weightKg: (json['weightKg'] as num).toDouble(),
      );
}
