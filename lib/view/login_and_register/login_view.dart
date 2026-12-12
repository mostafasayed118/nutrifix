import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/auth/auth_controller.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/core/utils/validators/validators.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/round_textfield.dart';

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
        color: context.appColors.primaryColor1,
      ),
      child: Scaffold(
        backgroundColor: context.appColors.backgroundColor,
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
                        AppLocalizations.of(context).heyThere,
                        style: TextStyle(
                          color: context.appColors.primaryColor2,
                          fontSize: 16,
                          fontFamily: AppConstants.fontFamilyBody,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        AppLocalizations.of(context).welcomeBack,
                        style: TextStyle(
                          color: context.appColors.primaryText,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppConstants.fontFamilyBody,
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
                        validator: (value) => TextValidator.validateEmail(value,
                            l10n: AppLocalizations.of(context)),
                        hintText: AppLocalizations.of(context).emailHint,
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
                        hintText: AppLocalizations.of(context).passwordHint,
                        obscureText: hidePassword,
                        iconPath: AppAssets.passwordIcon,
                        keyboardType: TextInputType.visiblePassword,
                        rightIcon: Tooltip(
                          message: hidePassword
                              ? l10n.showPassword
                              : l10n.hidePassword,
                          child: TextButton(
                            onPressed: () {
                              setState(() {
                                hidePassword = !hidePassword;
                              });
                            },
                            child: Container(
                              alignment: Alignment.center,
                              width: 48,
                              height: 48,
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
                      ),
                      SizedBox(height: media.width * 0.06),
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            AppRoutes.navigate(
                                context, AppRoutes.forgotPassword);
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Text(
                              AppLocalizations.of(context).forgotPassword,
                              textAlign: TextAlign.end,
                              style: TextStyle(
                                color: context.appColors.primaryColor2,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppConstants.fontFamilyBody,
                                decoration: TextDecoration.underline,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: media.width * 0.1),
                      NormalButton(
                        textColor: context.appColors.onPrimary,
                        text: AppLocalizations.of(context).login,
                        onPressed: () async {
                          if (!(loginFormKey.currentState?.validate() ??
                              false)) {
                            return;
                          }
                          setState(() => isLoading = true);
                          final AuthController controller =
                              ref.read(authControllerProvider.notifier);
                          try {
                            final SignInResult result = await controller.signIn(
                              email: emailController.text,
                              password: passwordController.text,
                            );
                            if (!context.mounted) return;
                            switch (result) {
                              case SignInFailure(:final reason):
                                showAppMessage(
                                  reason ==
                                          SignInFailureReason.invalidCredentials
                                      ? l10n.loginInvalidCredentials
                                      : l10n.loginCouldNotSignIn,
                                  success: false,
                                );
                                return;
                              case SignInNeedsVerification():
                                final verified = await AppRoutes.navigate<bool>(
                                  context,
                                  AppRoutes.verifyEmail,
                                );
                                if (!context.mounted) return;
                                if (verified != true) {
                                  // Still unverified: end this session and
                                  // hold the user at login until the address
                                  // is confirmed.
                                  await controller.signOutUnverified();
                                  if (!context.mounted) return;
                                  showAppMessage(
                                    l10n.verificationRequired,
                                    success: false,
                                  );
                                  return;
                                }
                                break;
                              case SignInAuthenticated():
                                break;
                            }
                            if (!context.mounted) return;
                            emailController.clear();
                            passwordController.clear();
                            showAppMessage(l10n.loginSuccessToast);
                            // W7: adopt the remote profile before Profile is
                            // first shown. Failures are silent and never block
                            // the navigation.
                            await controller.syncProfile();
                            if (!context.mounted) return;
                            AppRoutes.replace(context, AppRoutes.mainTab);
                          } catch (_) {
                            if (!context.mounted) return;
                            showAppMessage(
                              l10n.loginCouldNotSignIn,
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
                          AppRoutes.navigate(context, AppRoutes.register);
                        },
                        child: Wrap(
                          alignment: WrapAlignment.center,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          spacing: 4,
                          children: [
                            Text(
                              AppLocalizations.of(context).dontHaveAccount,
                              style: TextStyle(
                                color: context.appColors.primaryText,
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                fontFamily: AppConstants.fontFamilyBody,
                              ),
                            ),
                            Text(
                              AppLocalizations.of(context).register,
                              style: TextStyle(
                                color: context.appColors.primaryColor2,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                fontFamily: AppConstants.fontFamilyBody,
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
}
