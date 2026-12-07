import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrifix/widget/on_boarding_page.dart';

import '../../support/pump_app.dart';

const Map<String, String> _page = <String, String>{
  'image': 'assets/images/on_1.png',
  'title': 'Track Your Goal',
  'subtitle': 'Track your workouts',
};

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
