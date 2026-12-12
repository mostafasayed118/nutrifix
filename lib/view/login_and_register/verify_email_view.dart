import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/composition/service_providers.dart';
import 'package:nutrifix/core/data/repositories/authentication_repository.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/app_logger.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// The N11 "Verify your email" screen.
///
/// Pops `true` only after the repository confirms the address is verified
/// (the "I've verified" action); leaving any other way pops `false`, which
/// callers treat as "still unverified". Kept as a full screen instead of a
/// dialog so the flow matches the Stitch N11 frame.
class VerifyEmailView extends ConsumerStatefulWidget {
  const VerifyEmailView({super.key, this.repository});

  /// Injected in tests; resolved from the provider container in the app.
  final AuthenticationRepository? repository;

  @override
  ConsumerState<VerifyEmailView> createState() => _VerifyEmailViewState();
}

class _VerifyEmailViewState extends ConsumerState<VerifyEmailView> {
  AuthenticationRepository get _repository =>
      widget.repository ?? ref.read(authenticationRepositoryProvider);

  bool _sending = false;
  bool _checking = false;
  bool _checkFailed = false;
  bool? _result;

  Future<void> _resend() async {
    if (_sending) {
      return;
    }
    setState(() => _sending = true);
    try {
      await _repository.resendVerificationEmail();
      if (!mounted) {
        return;
      }
      setState(() {
        _sending = false;
        _result = true;
      });
    } catch (error) {
      AppLogger.error('VerifyEmailView.resend', error);
      if (!mounted) {
        return;
      }
      setState(() {
        _sending = false;
        _result = false;
      });
    }
  }

  Future<void> _checkVerified() async {
    if (_checking) {
      return;
    }
    setState(() {
      _checking = true;
      _checkFailed = false;
    });
    bool verified;
    try {
      verified = await _repository.refreshEmailVerification();
    } catch (error) {
      AppLogger.error('VerifyEmailView.checkVerified', error);
      verified = false;
    }
    if (!mounted) {
      return;
    }
    if (verified) {
      Navigator.of(context).pop(true);
      return;
    }
    setState(() {
      _checking = false;
      _checkFailed = true;
    });
  }

  void _close() => Navigator.of(context).pop(false);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.appColors.backgroundColor,
      appBar: context.appBar(
        leading: appBarBackButton(
          key: const Key('verifyEmailBack'),
          onTap: _close,
        ),
        title: context.appBarTitle(l10n.verifyEmailTitle),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 112,
                    height: 112,
                    decoration: BoxDecoration(
                      color: context.appColors.lightGray,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.mark_email_read_outlined,
                      size: 52,
                      color: context.appColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    l10n.verifyEmailMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: context.appColors.gray,
                      fontSize: 14,
                      height: 1.5,
                      fontFamily: AppConstants.fontFamilyBody,
                    ),
                  ),
                  if (_result == true) ...[
                    const SizedBox(height: 14),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.done_all,
                          size: 18,
                          color: context.appColors.primaryText,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.verificationSent,
                          style: TextStyle(
                            color: context.appColors.primaryText,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            fontFamily: AppConstants.fontFamilyBody,
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_result == false) ...[
                    const SizedBox(height: 14),
                    Text(
                      l10n.verificationCouldNotSend,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appColors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  NormalButton(
                    textColor: context.appColors.onPrimary,
                    text: l10n.ok,
                    onPressed: _close,
                    backgroundColor: context.appColors.primarySurface,
                    widthSize: 300,
                    heightSize: 52,
                    borderColor: context.appColors.primarySurface,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _checking ? null : _checkVerified,
                    child: _checking
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            l10n.verifyEmailAlreadyVerified,
                            style: TextStyle(
                              color: context.appColors.primaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppConstants.fontFamilyBody,
                            ),
                          ),
                  ),
                  if (_checkFailed) ...[
                    const SizedBox(height: 8),
                    Text(
                      l10n.verificationRequired,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: context.appColors.red,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppConstants.fontFamilyBody,
                      ),
                    ),
                  ],
                  TextButton(
                    onPressed: _sending ? null : _resend,
                    child: _sending
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            l10n.resendVerification,
                            style: TextStyle(
                              color: context.appColors.primaryText,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppConstants.fontFamilyBody,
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
}
