import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class ErrorDialogNew extends StatelessWidget {
  final String message;

  const ErrorDialogNew({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.commonError),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}
