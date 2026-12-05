import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/helper/show_snack_bar.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/core/utils/validators/validators.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../widget/normal_button.dart';
import '../../widget/round_textfield.dart';

class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  RegisterViewState createState() => RegisterViewState();
}

class RegisterViewState extends ConsumerState<RegisterView> {
  bool hidePassword = true;
  bool hideConfirmPassword = true;
  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final countryController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final passwordController = TextEditingController();

  GlobalKey<FormState> registerFormKey = GlobalKey<FormState>();

  bool isLoading = false;

  @override
  void dispose() {
    fullNameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    countryController.dispose();
    confirmPasswordController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    return ModalProgressHUD(
      inAsyncCall: isLoading,
      progressIndicator: CircularProgressIndicator(
        color: AppColor.primaryColor1,
      ),
      child: Scaffold(
        backgroundColor: AppColor.backgroundColor,
        body: Form(
          key: registerFormKey,
          child: SingleChildScrollView(
            child: SafeArea(
              child: CenteredContent(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: media.width * 0.06),
                      Text(
                        AppStrings.heyThere,
                        style: TextStyle(
                          color: AppColor.primaryColor2,
                          fontSize: 16,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      Text(
                        AppStrings.createAnAccount,
                        style: TextStyle(
                          color: AppColor.primaryText,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                      SizedBox(height: media.width * 0.02),
                      Image.asset(AppAssets.logo, width: 100, height: 100),
                      SizedBox(height: media.width * 0.02),
                      RoundTextfield(
                        onChanged: (value) {
                          fullNameController.text = value;
                        },
                        controller: fullNameController,
                        validator: (value) => TextValidator.validateName(value),
                        hintText: AppStrings.fulNameHint,
                        iconPath: AppAssets.userIcon,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          phoneController.text = value;
                        },
                        validator: (value) =>
                            TextValidator.validatePhoneNumber(value),
                        controller: phoneController,
                        hintText: AppStrings.phoneHint,
                        iconPath: AppAssets.phoneIcon,
                        keyboardType: TextInputType.phone,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          emailController.text = value;
                        },
                        validator: (value) =>
                            TextValidator.validateEmail(value),
                        controller: emailController,
                        hintText: AppStrings.emailHint,
                        iconPath: AppAssets.emailIcon,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          countryController.text = value;
                        },
                        validator: (value) =>
                            TextValidator.validateCountry(value),
                        controller: countryController,
                        hintText: AppStrings.countryhint,
                        iconPath: AppAssets.countryIcon,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          passwordController.text = value;
                        },
                        validator: (value) =>
                            TextValidator.validatePassword(value),
                        controller: passwordController,
                        hintText: AppStrings.passwordHint,
                        obscureText: hidePassword,
                        iconPath: AppAssets.passwordIcon,
                        keyboardType: TextInputType.visiblePassword,
                        rightIcon: TextButton(
                          onPressed: () {
                            setState(() {
                              hidePassword = !hidePassword;
                            });
                          },
                          child: Container(
                            alignment: Alignment.center,
                            width: 22,
                            height: 22,
                            child: hidePassword
                                ? Image.asset(
                                    AppAssets.passwordEyeIcon,
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.contain,
                                  )
                                : Image.asset(AppAssets.passwordOfEyeIcon),
                          ),
                        ),
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          confirmPasswordController.text = value;
                        },
                        validator: (value) =>
                            TextValidator.validatecomfirmPassword(
                          value,
                          passwordController.text,
                        ),
                        controller: confirmPasswordController,
                        hintText: AppStrings.confirmPasswordHint,
                        obscureText: hideConfirmPassword,
                        iconPath: AppAssets.passwordIcon,
                        keyboardType: TextInputType.visiblePassword,
                        rightIcon: TextButton(
                          onPressed: () {
                            setState(() {
                              hideConfirmPassword = !hideConfirmPassword;
                            });
                          },
                          child: Container(
                            alignment: Alignment.center,
                            width: 22,
                            height: 22,
                            child: hideConfirmPassword
                                ? Image.asset(
                                    AppAssets.passwordEyeIcon,
                                    width: 22,
                                    height: 22,
                                    fit: BoxFit.contain,
                                  )
                                : Image.asset(AppAssets.passwordOfEyeIcon),
                          ),
                        ),
                      ),
                      SizedBox(height: media.width * 0.04),
                      SizedBox(height: media.width * 0.1),
                      NormalButton(
                        textColor: AppColor.onPrimary,
                        text: AppStrings.register,
                        onPressed: () async {
                          if (!(registerFormKey.currentState?.validate() ??
                              false)) {
                            return;
                          }
                          setState(() => isLoading = true);
                          try {
                            final auth = _authRepository();
                            await registerUser();
                            try {
                              await addUser();
                            } catch (error) {
                              try {
                                await auth.deleteCurrentUser();
                              } catch (cleanupError) {
                                AppLogger.error(
                                  'RegisterView.rollbackAccount',
                                  cleanupError,
                                );
                              }
                              rethrow;
                            }
                            if (!context.mounted) return;
                            fullNameController.clear();
                            phoneController.clear();
                            emailController.clear();
                            countryController.clear();
                            passwordController.clear();
                            confirmPasswordController.clear();
                            showSnackBar(
                              context,
                              l10n.registerSuccessToast,
                              AppColor.primaryColor1,
                            );
                            AppRoutes.replace(
                                context, AppRoutes.completeProfile);
                          } on FirebaseAuthException catch (e) {
                            if (!context.mounted) return;
                            final message = switch (e.code) {
                              'weak-password' => l10n.weekPasswordMessage,
                              'email-already-in-use' =>
                                l10n.emailAlreadyInUseMessage,
                              'invalid-email' => l10n.invalidEmailMessage,
                              'operation-not-allowed' =>
                                l10n.registerOperationNotAllowed,
                              'user-disabled' => l10n.registerUserDisabled,
                              _ => l10n.registerCouldNotCreate,
                            };
                            showSnackBar(context, message, AppColor.red);
                          } catch (_) {
                            if (!context.mounted) return;
                            showSnackBar(
                              context,
                              l10n.registerCouldNotCreate,
                              AppColor.red,
                            );
                          } finally {
                            if (mounted) {
                              setState(() => isLoading = false);
                            }
                          }
                        },
                        backgroundColor: AppColor.primarySurface,
                        widthSize: 330,
                        heightSize: 61,
                        borderColor: AppColor.primarySurface,
                        fontSize: 32,
                      ),
                      SizedBox(height: media.width * 0.04),
                      TextButton(
                        onPressed: () {
                          AppRoutes.replace(context, AppRoutes.login);
                        },
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 4,
                          children: [
                            Text(
                              AppStrings.alreadyHaveAccount,
                              style: TextStyle(
                                color: AppColor.primaryText,
                                fontSize: 14,
                                fontFamily: AppStrings.fontFamilyPoppins,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              AppStrings.login,
                              style: TextStyle(
                                color: AppColor.primaryColor2,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppStrings.fontFamilyPoppins,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: media.width * 0.04),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> addUser() {
    return _profileRepository().saveAccount(
      fullName: fullNameController.text,
      phoneNumber: phoneController.text,
      email: emailController.text,
      country: countryController.text,
    );
  }

  Future<void> registerUser() {
    return _authRepository().register(
      email: emailController.text,
      password: passwordController.text,
    );
  }

  AuthenticationRepository _authRepository() =>
      ref.read(authenticationRepositoryProvider);

  UserProfileRepository _profileRepository() =>
      ref.read(userProfileRepositoryProvider);
}
