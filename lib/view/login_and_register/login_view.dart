import 'package:firebase_auth/firebase_auth.dart';
import 'package:fitness_workout_app_1/core/cache/cache_helper.dart';
import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:fitness_workout_app_1/core/data/repositories/profile_sync_service.dart';
import 'package:fitness_workout_app_1/core/helper/show_snack_bar.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_colors.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/core/utils/responsive.dart';
import 'package:fitness_workout_app_1/forget_password/password_forget_page_one.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:fitness_workout_app_1/view/login_and_register/register_view.dart';
import 'package:fitness_workout_app_1/view/login_and_register/verification_email_dialog.dart';
import 'package:fitness_workout_app_1/view/main_tab/main_tab_view.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../widget/normal_button.dart';
import '../../widget/round_textfield.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  GlobalKey<FormState> loginFormKey = GlobalKey<FormState>();
  bool isLoading = false;
  bool hidePassword = true;

  final passwordController = TextEditingController();
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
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
        body: SingleChildScrollView(
          child: SafeArea(
            bottom: false,
            child: CenteredContent(
              child: Container(
                height: media.height - MediaQuery.paddingOf(context).vertical,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Form(
                  key: loginFormKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(height: media.width * 0.08),
                      Text(
                        AppStrings.heyThere,
                        style: TextStyle(
                          color: AppColor.primaryColor2,
                          fontSize: 16,
                          fontFamily: AppStrings.fontFamilyHind,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        AppStrings.welcomeBack,
                        style: TextStyle(
                          color: AppColor.primaryText,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyHind,
                        ),
                      ),
                      SizedBox(height: media.width * 0.05),
                      Image.asset(AppAssets.logo, width: 100, height: 100),
                      SizedBox(height: media.width * 0.05),
                      SizedBox(height: media.width * 0.08),
                      RoundTextfield(
                        onChanged: (value) {
                          emailController.text = value;
                        },
                        validator: (value) {
                          if (value!.isEmpty) {
                            return l10n.validationEmailRequired;
                          }
                          if (!value.contains('@')) {
                            return l10n.loginInvalidEmail;
                          }
                          return null;
                        },
                        hitText: AppStrings.emailHint,
                        iconPath: AppAssets.emailIcon,
                        keyboardType: TextInputType.emailAddress,
                        controller: emailController,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          passwordController.text = value;
                        },
                        validator: (value) {
                          if (value!.isEmpty) {
                            return l10n.validationPasswordRequired;
                          }
                          return null;
                        },
                        controller: passwordController,
                        hitText: AppStrings.passwordHint,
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
                      SizedBox(height: media.width * 0.06),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const PasswordForgetEmailPage(),
                                ),
                              );
                            },
                            child: Text(
                              AppStrings.forgotPassword,
                              style: TextStyle(
                                color: AppColor.primaryColor2,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppStrings.fontFamilyHind,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: media.width * 0.1),
                      NormalButton(
                        textColor: AppColor.onPrimary,
                        text: AppStrings.login,
                        onPressed: () async {
                          if (!(loginFormKey.currentState?.validate() ??
                              false)) {
                            return;
                          }
                          setState(() => isLoading = true);
                          try {
                            await loginUser();
                            final auth = _authRepository();
                            final needsVerification =
                                auth.emailNeedsVerification;
                            await Get.find<CacheHelper>().saveData(
                              key: AppStrings.onBoardingkey,
                              value: true,
                            );
                            if (!context.mounted) return;
                            if (needsVerification) {
                              final resend = await showDialog<bool>(
                                context: context,
                                builder: (dialogContext) =>
                                    VerificationEmailDialog(repository: auth),
                              );
                              if (!context.mounted) return;
                              if (resend == true) {
                                showSnackBar(
                                  context,
                                  l10n.verificationSent,
                                  AppColor.primaryColor1,
                                );
                              } else if (resend == false) {
                                showSnackBar(
                                  context,
                                  l10n.verificationCouldNotSend,
                                  AppColor.red,
                                );
                              }
                            }
                            if (!context.mounted) return;
                            emailController.clear();
                            passwordController.clear();
                            showSnackBar(
                              context,
                              l10n.loginSuccessToast,
                              AppColor.primaryColor1,
                            );
                            // W7: adopt the remote profile before Profile is
                            // first shown. Failures are silent and never block
                            // the navigation.
                            await Get.find<ProfileSyncService>().sync();
                            if (!context.mounted) return;
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const MainTabView(),
                              ),
                            );
                          } on FirebaseAuthException catch (e) {
                            if (!context.mounted) return;
                            const invalidCredentials = {
                              'user-not-found',
                              'wrong-password',
                              'invalid-credential',
                            };
                            showSnackBar(
                              context,
                              invalidCredentials.contains(e.code)
                                  ? l10n.loginInvalidCredentials
                                  : l10n.loginCouldNotSignIn,
                              AppColor.red,
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            showSnackBar(
                              context,
                              l10n.loginCouldNotSignIn,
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
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const RegisterView(),
                            ),
                          );
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              AppStrings.dontHaveAccount,
                              style: TextStyle(
                                color: AppColor.primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppStrings.fontFamilyHind,
                              ),
                            ),
                            Text(
                              AppStrings.register,
                              style: TextStyle(
                                color: AppColor.primaryColor2,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppStrings.fontFamilyHind,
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

  Future<void> loginUser() {
    return _authRepository().signIn(
      email: emailController.text,
      password: passwordController.text,
    );
  }

  AuthenticationRepository _authRepository() =>
      Get.find<AuthenticationRepository>();
}
