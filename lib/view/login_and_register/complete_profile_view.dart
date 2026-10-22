import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_workout_app_1/core/auth/local_auth.dart';
import 'package:fitness_workout_app_1/core/settings/local_profile.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/core/utils/validators/validators.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/what_your_goal_view.dart';
import 'package:flutter/material.dart';

import '../../widget/normal_button.dart';
import '../../widget/round_textfield.dart';

class CompleteProfileView extends StatefulWidget {
  const CompleteProfileView({super.key});

  @override
  State<CompleteProfileView> createState() => _CompleteProfileViewState();
}

class _CompleteProfileViewState extends State<CompleteProfileView> {
  final completeFormKey = GlobalKey<FormState>();
  final dateOfBirthController = TextEditingController();
  final genderController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  String? _selectedGender;

  /// Resolved lazily on first use: touching `FirebaseFirestore` while the
  /// widget is being built throws when Firebase is not initialized yet.
  CollectionReference get _usersExtraInfo =>
      FirebaseFirestore.instance.collection('usersExtraInfo');

  @override
  void initState() {
    super.initState();
    final profile = LocalProfile.read();
    dateOfBirthController.text = profile['dateOfBirth']?.toString() ?? '';
    heightController.text = profile['height']?.toString() ?? '';
    weightController.text = profile['weight']?.toString() ?? '';
    final gender = profile['gender']?.toString();
    if (gender != null && (gender == 'Male' || gender == 'Female')) {
      _selectedGender = gender;
      genderController.text = gender;
    }
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    final itemsGender = ["Male", 'Female'];
    return Scaffold(
      backgroundColor: AppColor.backgroundColor,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                Text(
                  AppStrings.completeProfileTitle,
                  style: TextStyle(
                    color: AppColor.primaryText,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                Text(
                  AppStrings.completeProfileSubTitle,
                  style: TextStyle(
                    color: AppColor.primaryColor2,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: AppStrings.fontFamilyPoppins,
                  ),
                ),
                SizedBox(height: media.width * 0.05),
                Image.asset(
                  AppAssets.completeProfile,
                  width: media.width,
                  fit: BoxFit.fitWidth,
                ),
                SizedBox(height: media.width * 0.05),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Form(
                    key: completeFormKey,
                    child: Column(
                      children: [
                        RoundTextfield(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.validationDateRequired;
                            }
                            return null;
                          },
                          hitText: AppStrings.chooseGenderHint,
                          controller: genderController,
                          iconPath: AppAssets.genderIcon,
                          rightIcon: DropdownButtonHideUnderline(
                            child: DropdownButton(
                              iconEnabledColor: AppColor.primaryText,
                              dropdownColor: AppColor.backgroundColor,
                              value: _selectedGender,
                              items: itemsGender
                                  .map(
                                    (value) => DropdownMenuItem(
                                      value: value,
                                      child: Row(
                                        children: [
                                          value == 'Male'
                                              ? Image.asset(
                                                  AppAssets.maleIcon,
                                                  width: 20,
                                                  height: 20,
                                                  fit: BoxFit.contain,
                                                )
                                              : Image.asset(
                                                  AppAssets.womanIcon,
                                                  width: 20,
                                                  height: 20,
                                                  fit: BoxFit.contain,
                                                ),
                                          const SizedBox(width: 8),
                                          Text(
                                            value == 'Male'
                                                ? l10n.male
                                                : l10n.female,
                                            style: TextStyle(
                                              color: AppColor.gray,
                                              fontSize: 16,
                                              fontWeight: FontWeight.w500,
                                              fontFamily:
                                                  AppStrings.fontFamilyPoppins,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (String? newValue) {
                                setState(() {
                                  _selectedGender = newValue;
                                  genderController.text = _selectedGender ?? '';
                                });
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: media.width * 0.05),
                        RoundTextfield(
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return l10n.validationDateRequired;
                            }
                            return null;
                          },
                          hitText: AppStrings.dateOfBirthHint,
                          controller: dateOfBirthController,
                          iconPath: AppAssets.dateIcon,
                          keyboardType: TextInputType.number,
                        ),
                        SizedBox(height: media.width * 0.05),
                        Row(
                          children: [
                            Expanded(
                              child: RoundTextfield(
                                validator: (value) {
                                  TextValidator.validateWeight(value);
                                  return null;
                                },
                                hitText: AppStrings.weightHint,
                                iconPath: AppAssets.weightIcon,
                                controller: weightController,
                                keyboardType: TextInputType.number,
                                maxLength: 3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 50,
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: AppColor.primaryG1,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                AppStrings.kg,
                                style: TextStyle(
                                  color: AppColor.onPrimary,
                                  fontSize: 12,
                                  fontFamily: AppStrings.fontFamilyHind,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: media.width * 0.05),
                        Row(
                          children: [
                            Expanded(
                              child: RoundTextfield(
                                validator: (value) {
                                  TextValidator.validateHeight(value);
                                  return null;
                                },
                                hitText: AppStrings.heightHint,
                                controller: heightController,
                                iconPath: AppAssets.heightIcon,
                                keyboardType: TextInputType.number,
                                maxLength: 3,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 50,
                              height: 50,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: AppColor.primaryG1,
                                ),
                                borderRadius: BorderRadius.circular(15),
                              ),
                              child: Text(
                                AppStrings.cm,
                                style: TextStyle(
                                  color: AppColor.onPrimary,
                                  fontSize: 12,
                                  fontFamily: AppStrings.fontFamilyHind,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: media.width * 0.07),
                        NormalButton(
                          textColor: AppColor.onPrimary,
                          text: AppStrings.next,
                          onPressed: () async {
                            await addUserExtraInfo();
                            if (!context.mounted) return;
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => WhatYourGoalView(),
                              ),
                            );
                          },
                          backgroundColor: AppColor.primarySurface,
                          widthSize: 330,
                          heightSize: 61,
                          borderColor: AppColor.primarySurface,
                          fontSize: 30,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> addUserExtraInfo() {
    if (LocalAuth.enabled) {
      return LocalProfile.merge({
        'dateOfBirth': dateOfBirthController.text,
        'gender': _selectedGender,
        'weight': weightController.text,
        'height': heightController.text,
      });
    }
    // Call the user's CollectionReference to add a new user
    return _usersExtraInfo.add({
      'dateOfBirth': dateOfBirthController.value.text,
      'weight': weightController.value.text,
      'height': heightController.value.text,
      'uid': FirebaseAuth.instance.currentUser!.uid,
      'createdAt': DateTime.now(),
    });
  }
}
