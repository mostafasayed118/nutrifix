import 'package:fitness_workout_app_1/core/data/repositories/authentication_repository.dart';
import 'package:fitness_workout_app_1/core/utils/app_logger.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

/// Asks an unverified user to resend the verification email.
///
/// Pops `true` when the email was sent, `false` when sending failed, and
/// `null` when the user dismissed the dialog.
class VerificationEmailDialog extends StatefulWidget {
  const VerificationEmailDialog({super.key, required this.repository});

  final AuthenticationRepository repository;

  @override
  State<VerificationEmailDialog> createState() =>
      _VerificationEmailDialogState();
}

class _VerificationEmailDialogState extends State<VerificationEmailDialog> {
  bool _sending = false;

  Future<void> _resend() async {
    if (_sending) {
      return;
    }
    setState(() => _sending = true);
    try {
      await widget.repository.resendVerificationEmail();
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      AppLogger.error('VerificationEmailDialog.resend', error);
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.verifyEmailTitle),
      content: Text(l10n.verifyEmailMessage),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.ok),
        ),
        TextButton(
          onPressed: _sending ? null : _resend,
          child: _sending
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l10n.resendVerification),
        ),
      ],
    );
  }
}
