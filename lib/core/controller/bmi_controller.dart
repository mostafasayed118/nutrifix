import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';

class BMIController extends GetxController {
  RxString gender = AppStrings.male.obs;
  RxInt weight = 60.obs;
  RxInt age = 20.obs;
  RxDouble height = 100.0.obs;
  RxString bmi = "".obs;
  RxDouble tempBMI = 0.0.obs;
  RxString bmiStatus = "".obs;
  Rx<Color> colorStattus = AppColor.primaryColor1.obs;

  /// Text-safe twin of [colorStattus]. The ring keeps the bright status
  /// fill, the labels use ink that clears WCAG body text on the card.
  Rx<Color> colorStattusText = AppColor.primaryText.obs;

  void genderHandle(String value) {
    gender.value = value;
  }

  void calculatorBMI() {
    var hMeter = height / 100;
    tempBMI.value = weight / (hMeter * hMeter);
    bmi.value = tempBMI.toStringAsFixed(1);
    tempBMI.value = double.parse(bmi.value);
    findStatus();
  }

  void findStatus() {
    if (tempBMI.value < 18.5) {
      bmiStatus.value = "UnderWeight";
      colorStattus.value = AppColor.warning;
      colorStattusText.value = AppColor.warningText;
    } else if (tempBMI.value < 25) {
      bmiStatus.value = "Normal";
      colorStattus.value = AppColor.success;
      colorStattusText.value = AppColor.successText;
    } else if (tempBMI.value < 30) {
      bmiStatus.value = "OverWeight";
      colorStattus.value = AppColor.dangerSoft;
      colorStattusText.value = AppColor.dangerSoftText;
    } else if (tempBMI.value < 35) {
      bmiStatus.value = "OBESE";
      colorStattus.value = AppColor.red;
      colorStattusText.value = AppColor.dangerText;
    } else {
      bmiStatus.value = "Extremely OBESE";
      colorStattus.value = AppColor.black;
      colorStattusText.value = AppColor.black;
    }
  }
}
