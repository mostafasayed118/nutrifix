import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/models/river_ai_model.dart';
import 'package:nutrifix/core/settings/ai_model_store.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/ai_model_dropdown.dart';

import '../support/pump_app.dart';

void main() {
  setUp(AiModelStore.resetForTest);
  tearDown(AiModelStore.resetForTest);

  testWidgets('lists the catalog and persists the chosen model',
      (tester) async {
    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: AiModelDropdown(),
          ),
        ),
      ),
    );

    expect(find.text('DeepSeek V4.1 Flash'), findsOneWidget);

    await tester.tap(find.byType(DropdownButtonFormField<RiverAiModel>));
    await tester.pumpAndSettle();

    for (final model in RiverAiModel.available) {
      expect(find.text(model.label), findsWidgets);
    }

    await tester.tap(find.text('GLM 5.3 Flash').last);
    await tester.pumpAndSettle();

    expect(AiModelStore.selected.id, 'zai-org/GLM-5.3-Flash');
    expect(find.text('GLM 5.3 Flash'), findsOneWidget);
  });
}
