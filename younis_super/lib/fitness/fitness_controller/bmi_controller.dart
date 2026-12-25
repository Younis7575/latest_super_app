import 'package:get/get.dart';

class BMIController extends GetxController {
  var mKg = 0.0.obs;  // Weight in kg
  var mCm = 0.0.obs;  // Height in cm
  var mBMI = 0.0.obs; // BMI value

  // Method to convert lbs to kg
  void convertLbsToKg(double weight, String weightUnit) {
    mKg.value = weightUnit == 'lbs' ? weight * 0.453592 : weight; // Convert lbs to kg
  }

  // Method to convert feet to cm
  void convertFeetToCm(double height, String heightUnit) {
    mCm.value = heightUnit == 'feet' ? height * 30.48 : height; // Convert feet to cm
  }

  // Method to calculate BMI
  void calculateBMI() {
    if (mKg.value > 0 && mCm.value > 0) {
      double heightInMeters = mCm.value * 0.01; // Convert cm to meters
      mBMI.value = mKg.value / (heightInMeters * heightInMeters); // BMI formula
    }
  }
}
