/// BMI category thresholds (WHO standards)
class BMICategories {
  static const String underweight = 'Underweight';
  static const String normal = 'Normal weight';
  static const String overweight = 'Overweight';
  static const String obese = 'Obese';

  static String getCategory(double bmi) {
    if (bmi < 18.5) return underweight;
    if (bmi < 25) return normal;
    if (bmi < 30) return overweight;
    return obese;
  }
}

/// Unit types
enum WeightUnit { kg, lbs }
enum HeightUnit { cm, ft }
