import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/auth/local_auth.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/validators/validators.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/round_textfield.dart';

class PasswordForgetEmailPage extends ConsumerStatefulWidget {
  const PasswordForgetEmailPage({super.key});

  /// Test seam so each test can inject its own repository.
  @visibleForTesting
  static AuthenticationRepository Function()? repositoryFactory;

  @override
  ConsumerState<PasswordForgetEmailPage> createState() =>
      _PasswordForgetEmailPageState();
}

class _PasswordForgetEmailPageState
    extends ConsumerState<PasswordForgetEmailPage> {
  //############ password forget page one API ########################
  final _emailController = TextEditingController();
  GlobalKey<FormState> resetPasswordFormKey = GlobalKey<FormState>();
  bool _sending = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<bool> passwordRest() async {
    final l10n = AppLocalizations.of(context);
    try {
      await _authRepository().sendPasswordResetEmail(
        _emailController.text.trim(),
      );
    } on LocalAuthException {
      if (!mounted) return false;
      showAppMessage(
        l10n.forgotPasswordOfflineUnavailable,
        success: false,
      );
      return false;
    } on FirebaseAuthException catch (error) {
      // Only "no such account" is neutral; a network or quota failure must be
      // visible or the user waits for an email that was never sent.
      if (error.code != 'user-not-found') {
        if (!mounted) return false;
        showAppMessage(
          l10n.forgotPasswordCouldNotSend,
          success: false,
        );
        return false;
      }
    } catch (_) {
      if (!mounted) return false;
      showAppMessage(
        l10n.forgotPasswordCouldNotSend,
        success: false,
      );
      return false;
    }
    if (!mounted) return false;
    showAppMessage(l10n.forgotPasswordCheckEmail);
    return true;
  }

  AuthenticationRepository _authRepository() {
    final override = PasswordForgetEmailPage.repositoryFactory;
    if (override != null) {
      return override();
    }
    return ref.read(authenticationRepositoryProvider);
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: context.appBar(
        backgroundColor: context.appColors.white,
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          onTap: () {
            Navigator.pop(context);
          },
        ),
      ),
      backgroundColor: context.appColors.white,
      body: SingleChildScrollView(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              children: [
                SizedBox(height: media.width * 0.01),
                Image.asset(
                  'assets/images/openlock.png',
                  width: media.width * 0.4,
                ),
                SizedBox(height: media.width * 0.05),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  child: Form(
                    key: resetPasswordFormKey,
                    child: Column(
                      children: [
                        Text(
                          l10n.forgotPasswordTitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: context.appColors.primaryText,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppConstants.fontFamilyKhand,
                          ),
                        ),
                        SizedBox(height: media.width * 0.08),
                        RoundTextfield(
                          controller: _emailController,
                          validator: (value) => TextValidator.validateEmail(
                              value,
                              l10n: AppLocalizations.of(context)),
                          hintText: l10n.forgotPasswordEmailHint,
                          iconPath: AppAssets.emailIcon,
                          keyboardType: TextInputType.emailAddress,
                        ),
                        SizedBox(height: media.width * 0.3),
                        NormalButton(
                          textColor: context.appColors.primaryText,
                          text: _sending
                              ? l10n.commonLoading
                              : l10n.forgotPasswordSendButton,
                          onPressed: () async {
                            if (_sending) {
                              return;
                            }
                            if (resetPasswordFormKey.currentState!.validate()) {
                              setState(() => _sending = true);
                              try {
                                final sent = await passwordRest();
                                if (!context.mounted || !sent) {
                                  return;
                                }
                                // Normal flow: Login is underneath, so pop
                                // back to it. Direct entry (no Login below)
                                // replaces with a fresh Login instead.
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                } else {
                                  AppRoutes.navigate(
                                    context,
                                    AppRoutes.login,
                                  );
                                }
                              } finally {
                                if (mounted) {
                                  setState(() => _sending = false);
                                }
                              }
                            } else {
                              showAppMessage(
                                l10n.forgotPasswordInvalidEmail,
                                success: false,
                              );
                            }
                          },
                          backgroundColor: context.appColors.white,
                          widthSize: 330,
                          heightSize: 50,
                          borderColor: context.appColors.primaryText,
                          fontSize: 32,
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
}
