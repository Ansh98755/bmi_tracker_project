import '../constants/app_constants.dart';

/// BMI calculation and conversions
class BMICalculator {
  /// BMI = weight(kg) / (height(m))²
  static double calculate(double weightKg, double heightM) {
    if (heightM <= 0) return 0;
    return weightKg / (heightM * heightM);
  }

  /// Convert lbs to kg
  static double lbsToKg(double lbs) => lbs * 0.453592;

  /// Convert kg to lbs
  static double kgToLbs(double kg) => kg / 0.453592;

  /// Convert cm to meters
  static double cmToM(double cm) => cm / 100;

  /// Convert feet+inches to meters
  static double ftInchesToM(int feet, int inches) {
    final totalInches = feet * 12 + inches;
    return totalInches * 0.0254;
  }

  /// Get BMI category
  static String getCategory(double bmi) => BMICategories.getCategory(bmi);
}
