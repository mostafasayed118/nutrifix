import 'package:firebase_auth/firebase_auth.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/helper/show_snack_bar.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';

import '../../widget/normal_button.dart';
import '../../widget/round_textfield.dart';

class LoginView extends ConsumerStatefulWidget {
  const LoginView({super.key});

  @override
  ConsumerState<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends ConsumerState<LoginView> {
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
                // Pin the designed height as a minimum only, so the form can
                // scroll when a large text scale makes it taller.
                constraints: BoxConstraints(
                  minHeight:
                      media.height - MediaQuery.paddingOf(context).vertical,
                ),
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
                          fontFamily: AppStrings.fontFamilyBody,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        AppStrings.welcomeBack,
                        style: TextStyle(
                          color: AppColor.primaryText,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppStrings.fontFamilyBody,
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
                        hintText: AppStrings.emailHint,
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
                      SizedBox(height: media.width * 0.06),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: GestureDetector(
                          onTap: () {
                            AppRoutes.navigate(
                                context, AppRoutes.forgotPassword);
                          },
                          child: Text(
                            AppStrings.forgotPassword,
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              color: AppColor.primaryColor2,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppStrings.fontFamilyBody,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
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
                            // Post-auth bookkeeping must never turn a good
                            // sign-in into a reported failure, so each step
                            // logs its own errors and carries on.
                            try {
                              await ref.read(cacheHelperProvider).saveData(
                                    key: AppStrings.onBoardingkey,
                                    value: true,
                                  );
                            } catch (error) {
                              AppLogger.error(
                                'LoginView.saveVisited',
                                error,
                              );
                            }
                            if (!context.mounted) return;
                            if (needsVerification) {
                              final verified = await AppRoutes.navigate<bool>(
                                context,
                                AppRoutes.verifyEmail,
                              );
                              if (!context.mounted) return;
                              if (verified != true) {
                                // Still unverified: end this session and
                                // hold the user at login until the address
                                // is confirmed.
                                try {
                                  await auth.signOut();
                                } catch (error) {
                                  AppLogger.error(
                                    'LoginView.signOutUnverified',
                                    error,
                                  );
                                }
                                if (!context.mounted) return;
                                showSnackBar(
                                  context,
                                  l10n.verificationRequired,
                                  AppColor.red,
                                );
                                return;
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
                            try {
                              await ref.read(profileSyncServiceProvider).sync();
                            } catch (error) {
                              AppLogger.error(
                                'LoginView.profileSync',
                                error,
                              );
                            }
                            if (!context.mounted) return;
                            AppRoutes.replace(context, AppRoutes.mainTab);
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
                          AppRoutes.navigate(context, AppRoutes.register);
                        },
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 4,
                          children: [
                            Text(
                              AppStrings.dontHaveAccount,
                              style: TextStyle(
                                color: AppColor.primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppStrings.fontFamilyBody,
                              ),
                            ),
                            Text(
                              AppStrings.register,
                              style: TextStyle(
                                color: AppColor.primaryColor2,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppStrings.fontFamilyBody,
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
      ref.read(authenticationRepositoryProvider);
}
