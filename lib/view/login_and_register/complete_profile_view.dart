import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/settings/local_profile.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/core/utils/validators/validators.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/round_textfield.dart';

enum CompleteProfileMode { onboarding, edit }

class CompleteProfileView extends ConsumerStatefulWidget {
  const CompleteProfileView({
    super.key,
    this.mode = CompleteProfileMode.onboarding,
  });

  final CompleteProfileMode mode;

  @override
  ConsumerState<CompleteProfileView> createState() =>
      _CompleteProfileViewState();
}

class _CompleteProfileViewState extends ConsumerState<CompleteProfileView> {
  final completeFormKey = GlobalKey<FormState>();
  final dateOfBirthController = TextEditingController();
  final genderController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();
  String? _selectedGender;

  @override
  void dispose() {
    dateOfBirthController.dispose();
    genderController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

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
      backgroundColor: context.appColors.backgroundColor,
      appBar: Navigator.of(context).canPop()
          ? context.appBar(
              centerTitle: false,
              leading: BackButton(color: context.appColors.primaryText),
            )
          : null,
      body: SingleChildScrollView(
        child: SafeArea(
          child: CenteredContent(
            child: Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Text(
                    AppLocalizations.of(context).completeProfileTitle,
                    style: TextStyle(
                      color: context.appColors.primaryText,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppConstants.fontFamilyPoppins,
                    ),
                  ),
                  Text(
                    AppLocalizations.of(context).completeProfileSubTitle,
                    style: TextStyle(
                      color: context.appColors.primaryColor2,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      fontFamily: AppConstants.fontFamilyPoppins,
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
                                return l10n.validationFieldRequired(
                                  l10n.aiMealFieldGender,
                                );
                              }
                              return null;
                            },
                            hintText:
                                AppLocalizations.of(context).chooseGenderHint,
                            controller: genderController,
                            iconPath: AppAssets.genderIcon,
                            rightIcon: DropdownButtonHideUnderline(
                              child: DropdownButton(
                                iconEnabledColor: context.appColors.primaryText,
                                dropdownColor:
                                    context.appColors.backgroundColor,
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
                                                color: context.appColors.gray,
                                                fontSize: 16,
                                                fontWeight: FontWeight.w500,
                                                fontFamily: AppConstants
                                                    .fontFamilyPoppins,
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
                                    genderController.text =
                                        _selectedGender ?? '';
                                  });
                                },
                              ),
                            ),
                          ),
                          SizedBox(height: media.width * 0.05),
                          RoundTextfield(
                            validator: (value) {
                              final text = value?.trim() ?? '';
                              if (text.isEmpty ||
                                  DateTime.tryParse(text) == null) {
                                return l10n.validationDateRequired;
                              }
                              return null;
                            },
                            hintText:
                                AppLocalizations.of(context).dateOfBirthHint,
                            controller: dateOfBirthController,
                            iconPath: AppAssets.dateIcon,
                            keyboardType: TextInputType.none,
                            onTap: _pickDateOfBirth,
                          ),
                          SizedBox(height: media.width * 0.05),
                          Row(
                            children: [
                              Expanded(
                                child: RoundTextfield(
                                  validator: (value) =>
                                      TextValidator.validateWeight(value,
                                          l10n: AppLocalizations.of(context)),
                                  hintText:
                                      AppLocalizations.of(context).weightHint,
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
                                    colors: context.appColors.primaryG1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  AppLocalizations.of(context).kg,
                                  style: TextStyle(
                                    color: context.appColors.onPrimary,
                                    fontSize: 12,
                                    fontFamily: AppConstants.fontFamilyBody,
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
                                  validator: (value) =>
                                      TextValidator.validateHeight(value,
                                          l10n: AppLocalizations.of(context)),
                                  hintText:
                                      AppLocalizations.of(context).heightHint,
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
                                    colors: context.appColors.primaryG1,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  AppLocalizations.of(context).cm,
                                  style: TextStyle(
                                    color: context.appColors.onPrimary,
                                    fontSize: 12,
                                    fontFamily: AppConstants.fontFamilyBody,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: media.width * 0.07),
                          NormalButton(
                            textColor: context.appColors.onPrimary,
                            text: widget.mode == CompleteProfileMode.edit
                                ? AppLocalizations.of(context).done
                                : AppLocalizations.of(context).next,
                            onPressed: () async {
                              if (!(completeFormKey.currentState?.validate() ??
                                  false)) {
                                return;
                              }
                              try {
                                await addUserExtraInfo();
                                if (!context.mounted) return;
                                if (widget.mode == CompleteProfileMode.edit) {
                                  Navigator.pop(context, true);
                                  return;
                                }
                                AppRoutes.replace(
                                    context, AppRoutes.whatYourGoal);
                              } catch (_) {
                                if (!context.mounted) return;
                                showAppMessage(
                                  l10n.profileCouldNotSave,
                                  success: false,
                                );
                              }
                            },
                            backgroundColor: context.appColors.primarySurface,
                            widthSize: 330,
                            heightSize: 61,
                            borderColor: context.appColors.primarySurface,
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
      ),
    );
  }

  Future<void> _pickDateOfBirth() async {
    final today = DateTime.now();
    final parsed = DateTime.tryParse(dateOfBirthController.text);
    final initialDate = parsed != null && !parsed.isAfter(today)
        ? parsed
        : DateTime(today.year - 18, today.month, today.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (picked == null || !mounted) return;
    setState(() {
      dateOfBirthController.text = _isoDate(picked);
    });
  }

  String _isoDate(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  Future<void> addUserExtraInfo() {
    return _profileRepository().saveExtraInfo(
      dateOfBirth: dateOfBirthController.text,
      gender: _selectedGender,
      weight: weightController.text,
      height: heightController.text,
    );
  }

  UserProfileRepository _profileRepository() =>
      ref.read(userProfileRepositoryProvider);
}
