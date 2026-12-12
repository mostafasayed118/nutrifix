import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/widget/on_boarding_page.dart';

import '../../support/pump_app.dart';

const OnboardingPageData _page = OnboardingPageData(
  image: 'assets/images/on_1.png',
  title: 'Track Your Goal',
  subtitle: 'Track your workouts',
);

void main() {
  testWidgets('renders the onboarding title and subtitle', (tester) async {
    await tester.pumpApp(
      const MaterialApp(
        home: Scaffold(body: OnBoardingPage(pageObject: _page)),
      ),
    );
    await tester.pump();

    expect(tester.takeException(), isNull);
    expect(find.text('Track Your Goal'), findsOneWidget);
    expect(find.text('Track your workouts'), findsOneWidget);
  });
}
