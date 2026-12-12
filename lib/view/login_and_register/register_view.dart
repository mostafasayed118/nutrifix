import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/data/repositories/user_profile_repository.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/core/utils/validators/validators.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/round_textfield.dart';

class RegisterView extends ConsumerStatefulWidget {
  const RegisterView({super.key});

  @override
  ConsumerState<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends ConsumerState<RegisterView> {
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
        color: context.appColors.primaryColor1,
      ),
      child: Scaffold(
        backgroundColor: context.appColors.backgroundColor,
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
                        AppLocalizations.of(context).heyThere,
                        style: TextStyle(
                          color: context.appColors.primaryColor2,
                          fontSize: 16,
                          fontFamily: AppConstants.fontFamilyPoppins,
                        ),
                      ),
                      Text(
                        AppLocalizations.of(context).createAnAccount,
                        style: TextStyle(
                          color: context.appColors.primaryText,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppConstants.fontFamilyPoppins,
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
                        validator: (value) => TextValidator.validateName(value,
                            l10n: AppLocalizations.of(context)),
                        hintText: AppLocalizations.of(context).fulNameHint,
                        iconPath: AppAssets.userIcon,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          phoneController.text = value;
                        },
                        validator: (value) => TextValidator.validatePhoneNumber(
                            value,
                            l10n: AppLocalizations.of(context)),
                        controller: phoneController,
                        hintText: AppLocalizations.of(context).phoneHint,
                        iconPath: AppAssets.phoneIcon,
                        keyboardType: TextInputType.phone,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          emailController.text = value;
                        },
                        validator: (value) => TextValidator.validateEmail(value,
                            l10n: AppLocalizations.of(context)),
                        controller: emailController,
                        hintText: AppLocalizations.of(context).emailHint,
                        iconPath: AppAssets.emailIcon,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          countryController.text = value;
                        },
                        validator: (value) => TextValidator.validateCountry(
                            value,
                            l10n: AppLocalizations.of(context)),
                        controller: countryController,
                        hintText: AppLocalizations.of(context).countryhint,
                        iconPath: AppAssets.countryIcon,
                      ),
                      SizedBox(height: media.width * 0.04),
                      RoundTextfield(
                        onChanged: (value) {
                          passwordController.text = value;
                        },
                        validator: (value) => TextValidator.validatePassword(
                            value,
                            l10n: AppLocalizations.of(context)),
                        controller: passwordController,
                        hintText: AppLocalizations.of(context).passwordHint,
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
                          l10n: AppLocalizations.of(context),
                        ),
                        controller: confirmPasswordController,
                        hintText:
                            AppLocalizations.of(context).confirmPasswordHint,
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
                        textColor: context.appColors.onPrimary,
                        text: AppLocalizations.of(context).register,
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
                            showAppMessage(l10n.registerSuccessToast);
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
                            showAppMessage(message, success: false);
                          } on AccountCreatedSignInRequiredException {
                            // The account exists but could not be signed
                            // in on this device, and the rollback failed
                            // too: "try again" would be a dead end, so
                            // point at the existing account instead.
                            if (!context.mounted) return;
                            showAppMessage(
                              l10n.emailAlreadyInUseMessage,
                              success: false,
                            );
                          } catch (_) {
                            if (!context.mounted) return;
                            showAppMessage(
                              l10n.registerCouldNotCreate,
                              success: false,
                            );
                          } finally {
                            if (mounted) {
                              setState(() => isLoading = false);
                            }
                          }
                        },
                        backgroundColor: context.appColors.primarySurface,
                        widthSize: 330,
                        heightSize: 61,
                        borderColor: context.appColors.primarySurface,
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
                              AppLocalizations.of(context).alreadyHaveAccount,
                              style: TextStyle(
                                color: context.appColors.primaryText,
                                fontSize: 14,
                                fontFamily: AppConstants.fontFamilyPoppins,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              AppLocalizations.of(context).login,
                              style: TextStyle(
                                color: context.appColors.primaryColor2,
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppConstants.fontFamilyPoppins,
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
