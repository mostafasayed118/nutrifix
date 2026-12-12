import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/content/wger_models.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

/// One WGER exercise: main image (or a graceful placeholder when the
/// media is missing or fails to load, never re-hosted), description,
/// category, muscles and equipment.
class ExerciseDetailView extends StatelessWidget {
  const ExerciseDetailView({super.key, required this.exercise});

  final WgerExercise exercise;

  Widget _placeholder(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 220,
      width: double.infinity,
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          const Icon(Icons.fitness_center, size: 64),
          const SizedBox(height: 8),
          Text(l10n.wgerNoImage),
        ],
      ),
    );
  }

  Widget _fact(String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        value,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = exercise.imageUrl;
    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          if (imageUrl == null)
            _placeholder(context)
          else
            Image.network(
              imageUrl,
              height: 220,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _placeholder(context),
            ),
          const SizedBox(height: 16),
          if (exercise.descriptionText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(exercise.descriptionText),
            ),
          if (exercise.categoryName.isNotEmpty) _fact(exercise.categoryName),
          if (exercise.muscleNames.isNotEmpty)
            _fact(exercise.muscleNames.join(', ')),
          if (exercise.equipmentNames.isNotEmpty)
            _fact(exercise.equipmentNames.join(', ')),
        ],
      ),
    );
  }
}
