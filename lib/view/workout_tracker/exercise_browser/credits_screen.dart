import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/exercise_browser/exercise_browser_view.dart';

/// AppStorage flag set once the user has seen the WGER credits (gate v).
const String wgerCreditsKey = 'wgerCreditsAccepted';

Future<bool> isWgerCreditsAccepted() async {
  await AppStorage().ensureReady();
  return AppStorage().read<bool>(wgerCreditsKey) ?? false;
}

/// The CC-BY-SA credits screen (hard gate v): WGER data may only be
/// shown after this screen. The same screen also carries the Open Food
/// Facts ODbL attribution (Phase 4), reachable before any OFF data is
/// shown. As the entry gate ([gate] true) the
/// continue button records acceptance and replaces the route with the
/// exercise browser; from inside the browser it is a plain credits
/// page reached through the app-bar action.
class CreditsScreen extends StatelessWidget {
  const CreditsScreen({super.key, this.gate = true});

  final bool gate;

  Future<void> _continue(BuildContext context) async {
    await AppStorage().write(wgerCreditsKey, true);
    if (!context.mounted) {
      return;
    }
    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const ExerciseBrowserView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.wgerCreditsTitle)),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Icon(Icons.fitness_center, size: 56),
            const SizedBox(height: 24),
            Text(
              l10n.wgerCreditsBody,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            Text(
              l10n.offCreditsBody,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const Spacer(),
            if (gate)
              ElevatedButton(
                onPressed: () => _continue(context),
                child: Text(l10n.wgerCreditsContinue),
              ),
          ],
        ),
      ),
    );
  }
}
