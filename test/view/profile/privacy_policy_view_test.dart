import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/profile/privacy_policy_view.dart';

import '../../support/pump_app.dart';

void main() {
  testWidgets('renders the privacy policy title and AI disclosure', (
    tester,
  ) async {
    await tester.pumpApp(
      const MaterialApp(
        locale: Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: [Locale('en'), Locale('ar')],
        home: PrivacyPolicyView(),
      ),
    );

    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.textContaining('NutriFix collects'), findsOneWidget);
    expect(find.text('Data We Collect'), findsOneWidget);
  });
}
